"""Compact, versioned failure evidence shared by system Agents 2 and 3.

This module reports evidence; it neither repairs sources nor changes readiness.
Raw logs and inventories remain separate artifacts. Unknowns stay explicit.
"""
import hashlib
import json
import re
import shlex
import sys
from pathlib import Path

SCHEMA_VERSION = 1
MAX_BYTES = 49152
WINDOW_CYCLES = 4
MAX_EVENTS = 24
STATE_FIELDS = ('reset_n', 'host_valid', 'host_ready', 'enqueue_valid', 'enqueue_ready',
                'enqueue_fire', 'insertion_enable', 'dequeue', 'dispatch', 'completion', 'response_valid',
                'host_data', 'enqueue_payload', 'selected_index', 'insertion_index',
                'first_free_index', 'reuse_slot', 'queue_valid', 'queue_occupancy',
                'selected_payload', 'insertion_payload', 'refresh', 'service_pending',
                'row_hit', 'row_miss', 'row_closed', 'act', 'timing_state')


def sha256(path):
    value = hashlib.sha256()
    with Path(path).open('rb') as handle:
        for chunk in iter(lambda: handle.read(65536), b''):
            value.update(chunk)
    return value.hexdigest()


def reference(path):
    if not path:
        return None
    path = Path(path).resolve()
    return {'path': str(path), 'sha256': sha256(path) if path.is_file() else None,
            'available': path.is_file()}


def command_context(argv, cwd, **settings):
    return dict(settings, argv=[str(a) for a in argv], cwd=str(Path(cwd).resolve()),
                replay_command='cd {} && {}'.format(shlex.quote(str(Path(cwd).resolve())),
                    ' '.join(shlex.quote(str(a)) for a in argv)))


def records(text, marker):
    for number, line in enumerate((text or '').splitlines(), 1):
        if marker + '|' not in line:
            continue
        row = dict((k.strip(), v.strip()) for k, v in
                   (part.split('=', 1) for part in line.split(marker + '|', 1)[1].split('|') if '=' in part))
        row['log_line'] = number
        for key in ('cycle', 'id', 'transaction', 'slot'):
            if key in row:
                try: row[key] = int(row[key])
                except ValueError: row[key] = None
        yield row


def bounded(value, limit=600):
    """Do not accidentally embed compiler output or an entire event inventory."""
    if value is None or type(value) in (bool, int, float):
        return value
    if not isinstance(value, str):
        value = json.dumps(value, sort_keys=True)
    return value if len(value) <= limit else value[:limit] + ' [truncated; see supporting artifacts]'


def compact_event(event):
    keys = ('event', 'cycle', 'time', 'scenario', 'id', 'transaction', 'bank', 'address',
            'write', 'data', 'valid', 'ready', 'phase', 'log_line')
    return {key: bounded(event[key], 120) for key in keys if key in event}


def failure_candidates(result, text, timing=None):
    failures = []
    for original in result.get('failure_evidence', []):
        f = dict(original, evidence_origin='monitor_replay' if original.get('reason') else 'saved_uvm_checker')
        identity = re.search(r'\bid=(\d+)', str(f.get('expected', '')))
        if identity and f.get('transaction') is None: f['transaction'] = int(identity.group(1))
        if not f.get('reason'): f['reason'] = 'Trusted checker comparison failed'
        failures.append(f)
    for f in records(text, 'AGENT2_SYSTEM_FAILURE'):
        identity = re.search(r'\bid=(\d+)', str(f.get('expected', '')))
        if identity: f['transaction'] = int(identity.group(1))
        f.update(evidence_origin='saved_uvm_checker', reason='Trusted checker comparison failed')
        failures.append(f)
    for name, row in (timing or {}).items():
        for f in row.get('evidence', []):
            if f.get('result') == 'FAIL':
                failures.append(dict(f, requirement=name, reason='Timing comparison failed',
                    expected=f.get('required_cycles'), observed=f.get('measured_cycles'),
                    evidence_origin='timing_replay'))
    real = [f for f in failures if not f.get('verification_gap')]
    if not real:
        for number,line in enumerate((text or '').splitlines(),1):
            severity=re.match(r'^UVM_(ERROR|FATAL)\s+(?!:)(.*)',line)
            if not severity: continue
            source=re.search(r'(.*?)\((\d+)\)\s*@\s*([^:]+):',severity.group(2))
            values=re.search(r'expected\s+(.*?)\s+observed\s+(.*)',line)
            requirement=re.search(r'\bSYS-REQ-\d+\b',line)
            return {'reason':bounded(line),'evidence_origin':'uvm_severity','log_line':number,
                'requirement':requirement.group() if requirement else None,
                'expected':values.group(1) if values else None,'observed':values.group(2) if values else None,
                'time':source.group(3).strip() if source else None,
                'reported_source':{'path':source.group(1).strip(),'line':int(source.group(2))} if source else None}
    selected = real or failures
    if selected:
        # Simulator wall time and cycle counts are not interchangeable. Preserve
        # the first execution selected by the caller; sort only within it.
        return min(enumerate(selected), key=lambda item:
                   (item[1].get('cycle') if type(item[1].get('cycle')) is int else float('inf'), item[0]))[1]
    return {'reason': result.get('failure_detail') or result.get('failure_classification') or result.get('failure', {}).get('classification') or
            'Run failed without a recorded comparison', 'evidence_origin': 'execution_status'}


def source_context(report, failure, checker_files, text, rtl_files=()):
    """Save short source excerpts separately; never invent a precise callsite."""
    reason = str(failure.get('reason', ''))
    locations = []
    reported=failure.get('reported_source')
    if reported:
        known=[Path(path) for path in checker_files if Path(path).name==Path(reported['path']).name and Path(path).is_file()]
        if len(known)==1:
            locations.append((known[0],reported['line']-1,'simulator-reported checker source'))
    if failure.get('evidence_origin') == 'monitor_replay':
        source = Path(__file__).with_name('controller_verification.py')
        lines = source.read_text().splitlines()
        needle = reason if reason not in ('Dispatch changed accepted data', 'Service changed accepted data') else reason.rsplit(' ', 1)[0]
        hits = [i for i, line in enumerate(lines) if needle in line]
        if hits: locations.append((source, hits[0], 'independent monitor replay comparison'))
    # Exact expected strings localize runtime comparisons. Requirement IDs alone
    # can refer to many assertions and are deliberately labelled candidates.
    runtime = [f for f in records(text, 'AGENT2_SYSTEM_FAILURE') if f.get('cycle') == failure.get('cycle')]
    requirement = failure.get('requirement')
    for path in checker_files:
        path = Path(path)
        if not path.is_file() or path.suffix != '.sv': continue
        lines = path.read_text().splitlines()
        full_source = '\n'.join(lines)
        hits = []
        for call in re.finditer(r'check_requirement\(\s*"'+re.escape(str(requirement or ''))+r'".*?;',full_source,re.S):
            literals = re.findall(r'"((?:\\.|[^"\\])*)"',call.group())
            for literal in literals[1:]:
                parts = re.split(r'%[-+0-9.*]*[a-zA-Z]',literal)
                pattern = '.*?'.join(re.escape(part) for part in parts)
                if any(re.fullmatch(pattern,str(f.get('expected',''))) for f in runtime):
                    hits.append(full_source[:call.start()].count('\n'))
                    break
        exact = bool(hits)
        if not hits and requirement:
            hits = [i for i, line in enumerate(lines) if 'check_requirement(' in line and '"'+str(requirement)+'"' in line]
        for i in hits[:3]: locations.append((path, i, 'runtime comparison' if exact else 'requirement callsite candidate'))
    # Local RTL excerpts are context, not assertions that a particular module
    # caused the failure. Full source inventories remain external.
    for filename in rtl_files:
        path=Path(filename)
        if not path.is_file(): continue
        lines=path.read_text().splitlines()
        hits=[i for i,line in enumerate(lines) if re.search(r'req_mem_n\s*\[\s*insert_idx\s*\]\s*=|assign\s+enqueue_fire\s*=',line)]
        if hits: locations.append((path,hits[0],'RTL context; cause not established'))
    excerpts, sources = [], []
    for path, index, kind in locations[:6]:
        lines = path.read_text().splitlines()
        excerpt = {'source': reference(path), 'line': index+1, 'kind': kind,
                   'text': '\n'.join('{}: {}'.format(i+1, lines[i]) for i in
                                    range(max(0, index-3), min(len(lines), index+7)))}
        excerpts.append(excerpt)
        sources.append({'path': str(path.resolve()), 'line': index+1, 'kind': kind})
    report.artifact('debug_source_excerpts.json', data={'schema_version': 1, 'excerpts': excerpts})
    return {'source_locations': sources, 'reported_source':reported,
            'location_status': 'recorded' if sources or reported else 'not_observed',
            'source_excerpts': reference(Path(report.directory)/'debug_source_excerpts.json')}


def write_debug_handoff(report, agent, result, contract=None, events=(), simulation_text='',
                        paths=None, reproduction=None, checker_files=(), rtl_files=(), timing=None,
                        scenario=None, provenance_reference=None):
    """Create once per original failing execution. Never overwrite its evidence."""
    destination = Path(report.directory)/'debug_handoff.json'
    if destination.exists(): return str(destination)
    contract, paths = contract or {}, paths or {}
    first = failure_candidates(result, simulation_text, timing)
    cycle, identity = first.get('cycle'), first.get('transaction', first.get('id'))
    failure = {key: bounded(value) for key, value in (
        ('agent', agent), ('requirement_id', first.get('requirement', first.get('requirement_id'))),
        ('scenario', first.get('scenario') or scenario), ('cycle', cycle), ('time', first.get('time')),
        ('expected_value', first.get('expected')), ('observed_value', first.get('observed')),
        ('transaction_id', identity), ('reason', first.get('reason')), ('evidence_origin', first.get('evidence_origin')))}
    # IDs are checker identities, never physical controller tags.
    history = [compact_event(e) for e in events if identity is not None and e.get('id') == identity]
    stages = {}
    for stage in ('presented', 'accepted', 'dispatched', 'completed', 'response'):
        found = [e for e in history if e.get('event') == stage]
        stages[stage] = {'status': 'observed' if found else 'not_observed', 'events': found[:2]}
    if identity is not None and not stages['presented']['events']:
        accepted = stages['accepted']['events']
        if accepted:
            a = accepted[0]
            candidates = [e for e in events if e.get('event') == 'presented' and
                          type(e.get('cycle')) is int and e['cycle'] <= a['cycle'] and
                          all(e.get(k) == a.get(k) for k in ('bank', 'address', 'write', 'data'))]
            if candidates:
                stages['presented'] = {'status': 'inferred_association',
                    'association': 'nearest preceding equal request tuple; presentation has no controller transaction ID',
                    'events': [compact_event(candidates[-1])]}
    nearby = [compact_event(e) for e in events if type(cycle) is int and
              type(e.get('cycle')) is int and abs(e['cycle']-cycle) <= WINDOW_CYCLES]
    nearby.sort(key=lambda e: (abs(e['cycle']-cycle), e['cycle']))
    window = sorted(nearby[:MAX_EVENTS], key=lambda e: e['cycle'])
    states = [s for s in records(simulation_text, 'DEBUG_STATE') if type(cycle) is int and
              type(s.get('cycle')) is int and abs(s['cycle']-cycle) <= WINDOW_CYCLES]
    # Also retain the enqueue edge for the failing transaction, even if distant.
    acceptance = stages['accepted']['events']
    if acceptance and acceptance[0].get('cycle') != cycle:
        ac = acceptance[0].get('cycle')
        states += [s for s in records(simulation_text, 'DEBUG_STATE') if s.get('cycle') == ac and s not in states]
    acceptance_cycle=acceptance[0].get('cycle') if acceptance else None
    states.sort(key=lambda s: (0 if s.get('cycle')==acceptance_cycle else 1,
                              abs((s.get('cycle') or 0)-(cycle or 0)), s.get('log_line', 0)))
    candidate_states = len(states)
    states = states[:20]
    state_samples = []
    for state in sorted(states, key=lambda s: (s.get('cycle', 0), s['log_line'])):
        state_samples.append(dict({k: state.get(k) for k in ('cycle', 'time', 'phase', 'log_line')},
            signals={k: bounded(state[k], 128) for k in STATE_FIELDS if k in state}))
    availability = {key: {'status': 'observed' if any(key in s for s in states) else 'not_observed',
        'reason': None if any(key in s for s in states) else 'Not recorded in the selected execution/window'} for key in STATE_FIELDS}
    if failure['time'] is None:
        sample = next((s for s in states if s.get('cycle') == cycle and s.get('time') is not None), None)
        if sample: failure['time'] = sample['time']
    context = source_context(report, first, checker_files, simulation_text, rtl_files)
    runtime = [f for f in records(simulation_text, 'AGENT2_SYSTEM_FAILURE') if f.get('cycle') == cycle]
    context.update(comparison={'reason': bounded(first.get('reason')),
        'expected': bounded(first.get('expected')), 'observed': bounded(first.get('observed'))},
        runtime_comparisons=[{k: bounded(v) for k,v in f.items()} for f in runtime[:2]],
        sampling_convention=contract.get('sampling', 'not_observed'),
        expected_behavior_contract={'path': paths.get('contract'), 'acceptance': contract.get('request_acceptance'),
            'dispatch': contract.get('dispatch'), 'ordering': contract.get('ordering'),
            'reset_policy': contract.get('reset_outstanding_policy')})
    # One inventory file, referenced by the small bundle instead of repeated.
    upstream_inventory=reference(provenance_reference)
    provenance={'schema_version':1,'upstream_inventory':upstream_inventory}
    if not upstream_inventory or not upstream_inventory['available']:
        provenance['files']={'rtl': [reference(p) for p in rtl_files], 'checker': [reference(p) for p in checker_files]}
    report.artifact('debug_provenance.json', data=provenance)
    package = {'schema': 'ddr4.debug_handoff', 'schema_version': SCHEMA_VERSION,
        'first_failure': failure, 'observed_facts': {
            'transaction_identity_basis': 'Checker reconstructed queue-slot/serialized-service identity; no RTL transaction ID',
            'transaction_history': stages, 'surrounding_events': window,
            'window': {'radius_cycles': WINDOW_CYCLES, 'max_events': MAX_EVENTS,
                       'candidate_events': len(nearby), 'truncated': len(nearby)>MAX_EVENTS},
            'relevant_state': {'availability': availability, 'samples': state_samples,
                'sampling': 'pre: consuming posedge input #1step; post: same edge +1ps after NBA; values retain X/Z',
                'candidate_samples': candidate_states, 'truncated': candidate_states > len(states)}},
        'checker_context': context, 'reproduction': dict(reproduction or {}, parameters={
            'configuration':contract.get('configuration', {}),'controller_constants':contract.get('constants', {}),
            'widths':contract.get('widths', {})}),
        'provenance': {'inventory': reference(Path(report.directory)/'debug_provenance.json'),
            'checker_identity': result.get('checker_identity'),
            'supporting_artifacts': {k: reference(v) for k,v in paths.items() if v}},
        'suspected_causes': [], 'cause_status': 'not_established',
        'diagnostics': {'status': 'separate_supplementary_report_when_applicable',
            'report_path': str(Path(report.directory)/'diagnostics'/'diagnostic_report.json'), 'readiness_effect': 'none'},
        'original_verification': {k: result.get(k) for k in
            ('status', 'verification_readiness', 'ready_for_agent3', 'ready_for_backend')}}
    if len(json.dumps(package, indent=2).encode('utf-8')) > MAX_BYTES:
        package['observed_facts']['relevant_state']['samples'] = state_samples[:6]
        package['observed_facts']['surrounding_events'] = window[:8]
        package['observed_facts']['window']['truncated'] = True
        package['observed_facts']['relevant_state']['truncated'] = True
    if len(json.dumps(package, indent=2).encode('utf-8')) > MAX_BYTES:
        report.artifact('debug_extended_context.json',data={key:package[key] for key in ('checker_context','reproduction')})
        extended=reference(Path(report.directory)/'debug_extended_context.json')
        package['checker_context']={'extended_context':extended,'sampling_convention':bounded(contract.get('sampling'))}
        package['reproduction']={'extended_context':extended,
            'test_name':bounded((reproduction or {}).get('test_name')),'seed':(reproduction or {}).get('seed')}
    report.artifact('debug_handoff.json', data=package)
    report.update(debug_handoff=str(destination))
    return str(destination)


def _ensure_failure_handoff(report, error=None):
    """Fallback for authentication/early exceptions, with unknowns explicit."""
    if report.agent not in ('agent2', 'agent3'): return
    metadata = Path(report.run_dir)/'run.json'
    if not metadata.is_file() or json.loads(metadata.read_text()).get('mode') != 'system': return
    if (Path(report.directory)/'debug_handoff.json').is_file(): return
    def load(name):
        path = Path(report.directory)/name
        return json.loads(path.read_text()) if path.is_file() else {}
    result = load('system_report.json') or {'status': 'FAIL', 'failure_detail': str(error or report.data.get('failure_detail') or
                                                       'Stopped during '+str(report.data.get('phase')))}
    paths = {name: str(Path(report.run_dir)/relative) for name,relative in report.data.get('artifacts', {}).items()
             if name.endswith(('.log', '.json', '.txt')) and not name.startswith(('rtl_snapshot/', 'generation/'))}
    # Bound even the artifact index; report.json remains the complete index.
    paths = dict(list(sorted(paths.items()))[:10])
    write_debug_handoff(report, report.agent, result, load('controller_verification_contract.json'), paths=paths,
        reproduction=command_context([sys.executable]+sys.argv,Path.cwd(),scope='agent CLI; simulation did not start'))


def ensure_failure_handoff(report, error=None):
    # A reporting failure must never conceal the original exception or change
    # how the pipeline finalizes its original failed run.
    try:
        _ensure_failure_handoff(report, error)
    except Exception as problem:
        print('[DEBUG HANDOFF] Could not save failure evidence: '+str(problem), flush=True)
