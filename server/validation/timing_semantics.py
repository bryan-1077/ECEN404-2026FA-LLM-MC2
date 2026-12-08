"""Approved FSM semantics for timing observers (Python 3.6).

This is a deliberately bounded interpreter for the expanded FSM schema consumed
by fsm_generator.py. Counters measure time in the state containing their guard,
clear on transitions/reset, and outputs are Moore expressions. Unsupported
schemas retain a verification gap. Expected values never come from RTL text.
"""
import ast
import hashlib
import re


VERSION = 2
SAMPLING = 'consuming_edge_pre_state'


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def delay_budget(rule):
    """Use the approved observable delay in admission/settling budgets too."""
    return max([rule['required_cycles']] + [o.get('expected_cycles', rule['required_cycles'])
                                            for o in rule.get('observers', [])])


def expression(text, values):
    """Evaluate only the scalar expression subset of the approved FSM schema."""
    text = str(text).replace('&&', ' and ').replace('||', ' or ')
    text = re.sub(r'!(?!=)', ' not ', text).strip()
    def visit(node):
        if isinstance(node, ast.Expression): return visit(node.body)
        if isinstance(node, ast.Num): return node.n
        if isinstance(node, ast.Name):
            if node.id in values: return values[node.id]
            raise ValueError('Unresolved FSM symbol: ' + node.id)
        if isinstance(node, ast.Compare) and len(node.ops) == 1:
            left, right, op = visit(node.left), visit(node.comparators[0]), node.ops[0]
            for cls, result in ((ast.Eq, left == right), (ast.NotEq, left != right),
                                (ast.GtE, left >= right), (ast.Gt, left > right),
                                (ast.LtE, left <= right), (ast.Lt, left < right)):
                if isinstance(op, cls): return result
        if isinstance(node, ast.BoolOp):
            operands = [visit(v) for v in node.values]
            if isinstance(node.op, ast.And): return all(operands)
            if isinstance(node.op, ast.Or): return any(operands)
        if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.Not): return not visit(node.operand)
        raise ValueError('Unsupported approved FSM expression: ' + text)
    return visit(ast.parse(text, mode='eval'))


def fsm_model(spec):
    fsm = spec.get('state_machine')
    if spec.get('design_type') != 'fsm' or not isinstance(fsm, dict):
        raise ValueError('No approved expanded FSM schema')
    states, reset = fsm['states'], fsm['reset_state']
    if not states or any(not isinstance(s, str) for s in states) or reset not in states:
        raise ValueError('Unsupported FSM states/reset')
    ports = {p['name']: p for p in spec['ports']}
    counters = {}
    transitions = fsm['transitions']
    for tr in transitions:
        if tr['from'] not in states or tr['to'] not in states: raise ValueError('Unknown FSM state')
        for signal, _, threshold in re.findall(r'\b(\w+)\s*(>=|>|<=|<)\s*(\d+)\b', str(tr['condition'])):
            if signal not in ports:
                if signal in counters and counters[signal] != tr['from']:
                    raise ValueError('Counter used in multiple states')
                counters[signal] = tr['from']
    model = dict(states=states, reset_state=reset, transitions=transitions,
                 counters=counters, outputs=dict(spec.get('output_overrides', {})),
                 inputs=[p['name'] for p in spec['ports'] if p['direction'] == 'input'],
                 sampling=SAMPLING, schema='expanded_fsm_state_counters_v1')
    # The deterministic frontend generator supplies this documented suffix
    # binding when an expanded spec has no output_override. Require an exact
    # state suffix; other generator heuristics remain unsupported here.
    state_names = {s.upper(): s for s in states}
    for port in spec['ports']:
        if port['direction'] != 'output' or port['name'] in model['outputs']: continue
        suffix = port['name'].upper().rsplit('_', 1)[-1]
        if suffix in state_names and port.get('width') == 1:
            model['outputs'][port['name']] = 'current_state == ' + state_names[suffix]
    # Validate every expression before accepting an observation contract.
    values = dict((s, s) for s in states)
    values.update((p, 0) for p in model['inputs'])
    values.update((c, 0) for c in counters)
    values['current_state'] = reset
    for tr in transitions: expression(tr['condition'], values)
    for value in model['outputs'].values(): expression(value, values)
    return model


def initial_state(model):
    return dict(state=model['reset_state'], counters={c: 0 for c in model['counters']})


def values_for(model, state, inputs):
    values = dict((s, s) for s in model['states'])
    values.update((p, 0) for p in model['inputs'])
    values.update(inputs)
    values.update(state['counters'])
    values['current_state'] = state['state']
    return values


def output_value(model, state, signal):
    if signal not in model['outputs']: raise ValueError('Output lacks approved Moore semantics: ' + signal)
    return int(bool(expression(model['outputs'][signal], values_for(model, state, {}))))


def advance(model, state, inputs):
    values = values_for(model, state, inputs)
    target = state['state']
    for tr in model['transitions']:
        if tr['from'] == state['state'] and expression(tr['condition'], values):
            target = tr['to']; break
    return dict(state=target, counters={c: 0 if target != state['state'] else
                count + int(model['counters'][c] == state['state']) for c, count in state['counters'].items()})


def first_output(model, signal, inputs, bound):
    state = initial_state(model)
    for cycle in range(bound):
        if output_value(model, state, signal): return cycle
        state = advance(model, state, inputs(cycle))
    raise ValueError('Approved FSM has no bounded due/done transition')


def bank_contract(spec, rule, required):
    model = fsm_model(spec)
    done = next((p['name'] for p in spec['ports'] if p['direction'] == 'output' and
                 p['name'].lower() == rule.lower() + '_done'), None)
    if 'start' not in model['inputs'] or not done: raise ValueError('Unsupported timer event binding')
    guards = [int(n) for tr in model['transitions'] for c, n in
              re.findall(r'\b(\w+)\s*>=\s*(\d+)\b', str(tr['condition']))
              if c in model['counters']]
    if guards != [required]: raise ValueError('Approved timer threshold disagrees with resolved timing: ' + rule)
    # A delay observer cannot predict unobserved external stalls/cancellations.
    # The reviewed adapter supports autonomous progression after start.
    for tr in model['transitions']:
        state=dict(state=tr['from'],counters={c:0 for c in model['counters']})
        if output_value(model,state,done): continue
        dependencies=set(re.findall(r'\b\w+\b',str(tr['condition']))) & set(model['inputs'])
        if dependencies-{'start'}: raise ValueError('Bank timer depends on unobserved external control')
    delay = first_output(model, done, lambda cycle: {'start': int(cycle == 0)},
                         required + len(model['states']) + 8)
    if first_output(model,done,lambda cycle:{'start':1},required+len(model['states'])+8) != delay:
        raise ValueError('Bank delay depends on start pulse duration')
    return dict(model=model, start='start', end=done, expected_cycles=delay,
                raw_minimum_cycles=required, sampling=SAMPLING)


def refresh_contract(spec, required):
    model = fsm_model(spec)
    ports = {p['name']: p for p in spec['ports']}
    if ports.get('ref_req', {}).get('direction') != 'output' or 'ref_ack' not in model['inputs']:
        raise ValueError('Unsupported refresh request/ack binding')
    guards = [int(n) for tr in model['transitions'] for c, n in
              re.findall(r'\b(\w+)\s*>=\s*(\d+)\b', str(tr['condition'])) if c in model['counters']]
    if guards != [required]: raise ValueError('Approved refresh threshold disagrees with resolved tREFI')
    delay = first_output(model, 'ref_req', lambda cycle: {'ref_ack': 0}, required + len(model['states']) + 8)
    state = initial_state(model)
    for _ in range(delay): state = advance(model, state, {'ref_ack': 0})
    # Persistence and re-arm must be part of the approved specification itself.
    held = advance(model, state, {'ref_ack': 0})
    rearmed = advance(model, state, {'ref_ack': 1})
    if held != state or rearmed != initial_state(model):
        raise ValueError('Unreviewed refresh persistence/re-arm semantics')
    return dict(model=model, request='ref_req', acknowledge='ref_ack',
                expected_due_offset=delay, sampling=SAMPLING)
