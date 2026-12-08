"""Explicit Agent 4 startup contract; no design-state initialization or matching."""
if __package__:
    from .agent4_inputs import identifier
else:
    from agent4_inputs import identifier


DESIGN_TOP = '__agent4_design'
ENV_PREFIX = '__agent4_env_'


def resolve_contract(initial_state, controls, reset_cycles, reference):
    """A supplied control contract selects reset mode unless explicitly overridden."""
    clock, reset = reference.get('clock') or {}, reference.get('reset') or {}
    metadata = dict(clock=clock.get('name'), edge=clock.get('edge'), reset=reset.get('name'),
                    active=(0 if reset['active_low'] else 1) if type(reset.get('active_low')) is bool else None,
                    type=('synchronous' if reset['synchronous'] else 'asynchronous')
                    if type(reset.get('synchronous')) is bool else None)
    selected = dict(metadata)
    for key, value in controls.items():
        if value is not None:
            if metadata[key] is not None and value != metadata[key]:
                raise ValueError('Clock/reset option conflicts with manifest: ' + key)
            selected[key] = value
    mode = initial_state or ('reset' if reset_cycles is not None or any(v is not None for v in selected.values())
                             else 'unconstrained')
    if mode not in ('reset', 'unconstrained'):
        raise ValueError('Unsupported initial-state contract')
    if mode == 'unconstrained':
        if reset_cycles is not None:
            raise ValueError('--reset-cycles requires --initial-state reset')
        return dict(initial_state=mode, startup_reset_cycles=0,
                    comparison_scope='All outputs from the native initial state; no startup reset')
    if any(v is None for v in selected.values()):
        raise ValueError('Reset initial state requires clock, clock-edge, reset, reset-active and reset-type')
    identifier(selected['clock'])
    identifier(selected['reset'])
    if selected['clock'] == selected['reset']:
        raise ValueError('Clock and reset must be distinct scalar inputs')
    if selected['edge'] not in ('posedge', 'negedge') or selected['active'] not in (0, 1):
        raise ValueError('Invalid clock edge or reset polarity')
    if selected['type'] not in ('synchronous', 'asynchronous'):
        raise ValueError('Invalid reset type')
    cycles = 1 if reset_cycles is None else reset_cycles
    if type(cycles) is not int or not 1 <= cycles <= 1024:
        raise ValueError('Reset cycles must be between 1 and 1024')
    return dict(initial_state=mode, clock=dict(name=selected['clock'], edge=selected['edge']),
                reset=dict(name=selected['reset'], active=selected['active'], type=selected['type']),
                startup_reset_cycles=cycles, comparison_starts_after_cycles=cycles,
                comparison_scope='Every output from the first state after the startup reset; no extra settling cycles',
                later_inputs='All data inputs and subsequent resets unconstrained',
                clock_scope='Native clk2fflogic event model; all clock waveforms, both levels and between-edge observations',
                async_controls='Native clk2fflogic negative-hold-time semantics; asynchronous controls are not synchronized',
                dut_initialization='Preserve explicit initializers; uninitialized DUT state is not forced to a constant')


def validate_clock_contract(module, contract, mapping):
    """Validate environment controls, without restricting the DUT's state cells.

    clk2fflogic models actual clocks and asynchronous controls. The selected
    clock/edge controls only how the startup environment counts reset edges.
    Internal clocks, opposite edges, enables and asynchronous loads retain
    their native behavior. Unsupported cells fail native model construction.
    """
    ports = module['ports']
    clock = mapping[contract['clock']['name']]
    reset = mapping[contract['reset']['name']]
    for name in (clock, reset):
        if name not in ports or ports[name]['direction'] != 'input' or len(ports[name]['bits']) != 1:
            raise ValueError('Contract control must be a scalar input: ' + name)
    for name in module.get('netnames', {}):
        if name.startswith(ENV_PREFIX) or name.startswith('__agent4_dut'):
            raise ValueError('Reserved reset-contract name collision: ' + name)


def reset_wrapper(ports, contract, formal_top):
    """Common reset prefix, then compare every output forever, including later resets.

    Only the environment counter is initialized. DUT state is reached through
    actual reset transitions, so arbitrary data and unreset state are retained.
    """
    for name in ports:
        identifier(name)
        if name.startswith(ENV_PREFIX) or name.startswith('__agent4_dut'):
            raise ValueError('Reserved reset-contract port name: ' + name)
    def width(port):
        size, offset = len(port['bits']), port.get('offset', 0)
        if size == 1 and offset == 0 and not port.get('upto', 0):
            return ''
        left, right = (offset, offset + size - 1) if port.get('upto', 0) else (offset + size - 1, offset)
        return '[{}:{}] '.format(left, right)
    count = contract['startup_reset_cycles']
    bits = count.bit_length()
    phase, reset = ENV_PREFIX + 'phase', ENV_PREFIX + 'reset'
    lines = ['module ' + formal_top + '(', ',\n'.join('  {} wire {}{}'.format(
        p['direction'], width(p), name) for name, p in ports.items()), ');',
        "  reg [{}:0] {} = {}'d0;".format(bits - 1, phase, bits),
        '  always @({} {})'.format(contract['clock']['edge'], contract['clock']['name']),
        "    if ({} < {}'d{}) {} <= {} + 1'b1;".format(phase, bits, count, phase, phase),
        "  wire {} = ({} < {}'d{}) ? 1'b{} : {};".format(
            reset, phase, bits, count, contract['reset']['active'], contract['reset']['name'])]
    connections = []
    for index, (name, port) in enumerate(ports.items()):
        signal = reset if name == contract['reset']['name'] else name
        if port['direction'] == 'output':
            signal = ENV_PREFIX + 'out_' + str(index)
            lines += ['  wire {}{};'.format(width(port), signal),
                      "  assign {} = ({} == {}'d{}) ? {} : {}'d0;".format(
                          name, phase, bits, count, signal, len(port['bits']))]
        connections.append('.{}({})'.format(name, signal))
    lines += ['  ' + DESIGN_TOP + ' __agent4_dut (' + ', '.join(connections) + ');', 'endmodule', '']
    return '\n'.join(lines)
