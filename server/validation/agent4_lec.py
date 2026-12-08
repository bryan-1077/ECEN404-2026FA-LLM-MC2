#!/usr/bin/env python3
"""Agent 4: a native EQY RTL-to-mapped-netlist equivalence run.

EQY owns matching, partitioning and proof. PASS requires its global success;
failed cutpoint proofs alone are INCONCLUSIVE, not a confirmed design mismatch.
"""
import argparse
import json
import os
import re
import shutil
import signal
import tempfile
import threading
import time
from datetime import datetime, timezone
from pathlib import Path

if __package__:
    from .agent4_inputs import identifier, implementation, read_json, source_list
    from .agent4_process import run_command
else:
    from agent4_inputs import identifier, implementation, read_json, source_list
    from agent4_process import run_command


RIC3_ENGINE = 'aiger rIC3 -e ic3'
ENGINES = ('auto', RIC3_ENGINE, 'abc pdr', 'smtbmc z3', 'smtbmc bitwuzla')


def native_amendments(path):
    """Accept native matching/partition rules; EQY interprets every pattern."""
    text = Path(path).read_text()
    section = None
    allowed = {'match': ('gold-match',), 'partition': ('amend', 'merge')}
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        header = re.fullmatch(r'\[(match|partition)(?:\s+\S+)?\]', line)
        if header:
            section = header.group(1)
        elif not (section and line.split()[0] in allowed[section]
                  and len(line.split()) in (2, 3)):
            raise ValueError('EQY rules permit only [match ...]/gold-match and '
                             '[partition ...]/amend/merge directives')
    return text


def yosys_quote(value):
    value = str(value)
    if any(c in value for c in '\n\r\x00'):
        raise ValueError('Newline/NUL in Yosys argument')
    return '"' + value.replace('\\', '\\\\').replace('"', '\\"') + '"'


def atomic_json(path, value):
    path = Path(path)
    pending = path.with_suffix(path.suffix + '.tmp')
    pending.write_text(json.dumps(value, indent=2, sort_keys=True) + '\n')
    os.replace(pending, path)


def proof_coverage(work, gold, gate):
    """Audit native obligations, not infer matches or prove signal relations."""
    work = Path(work)
    nets, ports = gold['netnames'], gold['ports']
    def bits(fields):
        return {nets[name]['bits'][index] for name, indices in fields.items()
                for index in indices}
    listing = work / 'partition.list'
    parts = {}
    for line in listing.read_text().splitlines() if listing.is_file() else []:
        name = line.split()[1]
        if name in parts:
            raise ValueError('Duplicate native proof obligation: ' + name)
        parts[name] = read_json(work / 'partitions' / (name + '.json'))['partition']
    asserted = {bit for part in parts.values() for bit in bits(part['outbits'])}
    output_pairs = {(ports[name]['bits'][index], gate['ports'][name]['bits'][index])
                    for part in parts.values() for name, indices in part['outbits'].items()
                    if name in ports and ports[name]['direction'] == 'output'
                    for index in indices}
    inputs = {bit for p in ports.values() if p['direction'] == 'input' for bit in p['bits']}
    internal, missing = {}, {}
    for name, part in parts.items():
        premises = bits(part['inbits']) | bits(part['crossbits'])
        internal[name] = sorted(bit for bit in premises - inputs if isinstance(bit, int))
        missing[name] = sorted(set(internal[name]) - asserted)
    outputs, uncovered = [], []
    for name, p in ports.items():
        if p['direction'] != 'output':
            continue
        for index, bit in enumerate(p['bits']):
            label = '{}[{}]'.format(name, index)
            outputs.append(label)
            if (bit, gate['ports'][name]['bits'][index]) not in output_pairs:
                uncovered.append(label)
    internal = {n: b for n, b in internal.items() if b}
    missing = {n: b for n, b in missing.items() if b}
    return dict(valid=bool(outputs) and listing.is_file() and not uncovered and not missing,
                external_output_bits=len(outputs),
                uncovered_outputs=uncovered,
                required_partitions=list(parts), internal_premises=internal,
                missing_producers=missing)


def classify_proof(work, execution, ports, coverage=None):
    """Interpret native results; never treat EQY's generic FAIL as a mismatch."""
    work = Path(work)
    statuses, counterexamples, missing_receipts = {}, [], []
    listing = work / 'partition.list'
    for line in listing.read_text().splitlines() if listing.is_file() else []:
        name = line.split()[1]
        strategy = work / 'strategies' / name / 'prove'
        status = strategy / 'status'
        statuses[name] = status.read_text().split()[0] if status.is_file() else 'MISSING'
        native_status = strategy / name / 'status'
        if statuses[name] == 'PASS' and (not native_status.is_file() or
                native_status.read_text().split()[0] != 'PASS'):
            missing_receipts.append(name)
        if statuses[name] != 'FAIL':
            continue
        part = read_json(work / 'partitions' / (name + '.json'))['partition']
        # A counterexample with arbitrary internal cutpoint inputs need not be
        # reachable in the design. Only closed, observable cones confirm FAIL.
        closed = all(ports.get(net, {}).get('direction') == 'input'
                     for field in ('inbits', 'crossbits') for net in part[field])
        observable = bool(part['outbits']) and all(
            ports.get(net, {}).get('direction') == 'output' for net in part['outbits'])
        proof = strategy / name
        traces = sorted(str(p) for p in proof.glob('engine_*/trace*.vcd')
                        if 'induct' not in p.name.lower() and p.stat().st_size)
        if (closed and observable and traces and native_status.is_file()
                and native_status.read_text().split()[0] == 'FAIL'):
            counterexamples.append(dict(partition=name, traces=traces))
    timed_out = execution['timed_out'] or 'TIMEOUT' in statuses.values()
    passed, failed = (work / 'PASS').is_file(), (work / 'FAIL').is_file()
    verdict, reason = 'INCONCLUSIVE', 'EQY did not complete all equivalence obligations'
    if coverage is not None and not coverage['valid']:
        reason = 'Native obligation coverage or dependency closure is incomplete'
    elif timed_out:
        reason = 'EQY or a proof strategy timed out'
    elif execution.get('setup_only'):
        reason = 'Setup only; equivalence was not proved'
    elif execution['return_code'] == 0 and listing.is_file() and passed and not failed and not missing_receipts and statuses and all(
            s == 'PASS' for s in statuses.values()):
        verdict, reason = 'PASS', 'EQY successfully proved all equivalence obligations'
    elif execution['return_code'] == 2 and failed and not passed and counterexamples:
        verdict, reason = 'FAIL', 'Native counterexample in a closed observable output cone'
    return dict(verdict=verdict, reason=reason, timed_out=timed_out,
                partition_statuses=statuses, counterexamples=counterexamples,
                missing_proof_receipts=missing_receipts, coverage=coverage,
                tool_error=execution['return_code'] not in (0, 2) or 'ERROR' in statuses.values())


class LEC_Agent:
    def __init__(self, rtl_path, netlist=None, top_module=None, libraries=None,
                 include_dirs=None, rtl_files=None, implementation_top=None,
                 lec_handoff=None, report_root=None, timeout=1200, depth=20,
                 eqy='eqy', yosys='yosys', sv_frontend='auto', jobs=None,
                 sby_engine='auto', strategy='auto', preflight_only=False,
                 heartbeat_seconds=30, system=False, validation_run=None,
                 lec_config=None, eqy_amendments=None, proof_timeout=None):
        self.inputs = [rtl_path] if isinstance(rtl_path, (str, Path)) else list(rtl_path)
        self.netlists = [netlist] if isinstance(netlist, (str, Path)) else netlist or []
        self.top_module, self.implementation_top = top_module, implementation_top
        self.libraries, self.include_dirs = libraries or [], include_dirs or []
        self.explicit_files, self.lec_handoff = rtl_files or [], lec_handoff
        self.report_root, self.timeout, self.depth = report_root, timeout, depth
        self.eqy, self.yosys, self.frontend = eqy, yosys, sv_frontend
        self.jobs, self.engine, self.strategy = jobs, sby_engine, strategy
        self.preflight_only, self.heartbeat = preflight_only, heartbeat_seconds
        self.system, self.validation_run = system, validation_run
        self.lec_config, self.eqy_amendments = lec_config, eqy_amendments
        self.proof_timeout = proof_timeout

    def configure(self):
        # An explicitly selected profile also works with pipeline versions that
        # forward their own historical CLI defaults. Relative files use its base.
        path = self.lec_config or os.environ.get('AGENT4_LEC_CONFIG')
        if path:
            path = Path(path).resolve()
            settings = read_json(path)
            fields = dict(sby_engine='engine', timeout='timeout', proof_timeout='proof_timeout',
                          depth='depth', jobs='jobs', eqy_amendments='eqy_amendments')
            if not isinstance(settings, dict) or set(settings) - set(fields):
                raise ValueError('Unsupported Agent 4 run settings')
            for key, value in settings.items():
                if key == 'eqy_amendments' and value is not None:
                    value = str((path.parent / value).resolve())
                setattr(self, fields[key], value)
            (self.directory / 'lec_config.json').write_text(path.read_text())
            self.lec_config = str(path)
        if self.proof_timeout is None:
            self.proof_timeout = self.timeout
        for value in (self.timeout, self.proof_timeout, self.depth, self.jobs):
            if value is not None and (type(value) is not int or value < 1):
                raise ValueError('Timeouts, depth and jobs must be positive integers')
        self.amendments = native_amendments(self.eqy_amendments) if self.eqy_amendments else ''
        if self.eqy_amendments:
            (self.directory / 'amendments.eqy').write_text(self.amendments)

    def command(self, name, command, seconds):
        return run_command(command, self.directory, name, seconds,
                           self.environment, self.heartbeat)

    def configuration(self, rtl, selected):
        lines = []
        includes = list(dict.fromkeys([Path(p).resolve() for p in self.include_dirs] +
                                     [p.parent for p in rtl + selected['files']]))
        # The Verilog frontend takes -I literally; relative aliases also work
        # when the original source directory contains spaces or parentheses.
        for index, path in enumerate(includes):
            (self.directory / ('include_' + str(index))).symlink_to(path, target_is_directory=True)
        include_args = ' '.join('-I include_' + str(i) for i in range(len(includes)))
        for section, files, top in (('gold', rtl, self.top_module),
                                    ('gate', selected['files'], self.implementation_top)):
            lines.append('[' + section + ']')
            if section == 'gate':
                lines += ['read_liberty -ignore_miss_func ' + yosys_quote(p)
                          for p in selected['libraries']]
            if section == 'gold' and self.frontend in ('slang', 'slang_builtin'):
                if self.frontend == 'slang':
                    lines.append('plugin -i slang')
                (self.directory / 'rtl.f').write_text('\n'.join(
                    ['-I ' + yosys_quote(p) for p in includes] +
                    [yosys_quote(p) for p in files]) + '\n')
                lines.append('read_slang --top ' + top + ' -f rtl.f')
            else:
                lines.append('read_verilog -sv ' + include_args + ' ' +
                             ' '.join(yosys_quote(p) for p in files))
            if section == 'gate':
                for name, value in selected['parameters'].items():
                    # Handoff parameters are passed through the native command.
                    if not re.fullmatch(r"-?[0-9]+|[0-9]+'[sS]?[bBoOdDhH][0-9a-fA-FxXzZ_]+", str(value)):
                        raise ValueError('Unsupported parameter value: ' + str(value))
                    lines.append('chparam -set {} {} {}'.format(
                        identifier(name), value, top))
            # prep skips FF merging. Consolidate duplicate Liberty state before
            # clock lowering introduces separate sampled state for each copy.
            lines += ['prep -top ' + top + ' -flatten', 'hierarchy -simcheck',
                      'memory_map', 'opt_merge', 'clk2fflogic', 'opt_clean', 'check -assert']
            if top != self.top_module:
                lines.append('rename {} {}'.format(top, self.top_module))
            lines += ['write_json ' + section + '.json', '']
        lines += [self.amendments, '[strategy prove]', 'use sby', 'engine ' + self.engine,
                  'depth ' + str(self.depth), 'timeout ' + str(self.proof_timeout), '']
        return '\n'.join(lines)

    def execute(self):
        self.configure()
        if self.timeout <= 0 or self.depth <= 0 or self.heartbeat <= 0 or (self.jobs is not None and self.jobs < 1):
            raise ValueError('Timeout, depth, heartbeat and jobs must be positive')
        if self.strategy not in ('auto', 'sby') or self.engine not in ENGINES:
            raise ValueError('Only one native SBY prove strategy is supported')
        selected = implementation(self.lec_handoff, self.netlists, self.libraries, self.implementation_top)
        if any(a != b for a, b in selected['port_map'].items()):
            raise ValueError('Port remapping is not supported; designs must have the same interface')
        if not selected['libraries'] or any(p.suffix.lower() != '.lib' for p in selected['libraries']):
            raise ValueError('A functional Liberty (.lib) library is required')
        rtl, manifest, _ = source_list(self.inputs, self.explicit_files,
                                       selected['files'] + selected['libraries'])
        self.top_module = identifier(self.top_module or manifest.get('top_module'))
        self.implementation_top = identifier(selected['top'] or self.top_module)
        self.reference = dict(top=self.top_module, rtl_files=[str(p) for p in rtl],
                              validation_run=self.validation_run)
        self.backend = dict(top=self.implementation_top, netlist_files=[str(p) for p in selected['files']],
                            libraries=[str(p) for p in selected['libraries']])
        self.stage = 'tools'
        self.environment = dict(os.environ)
        self.eqy = str(Path(shutil.which(self.eqy) or self.eqy).resolve())
        self.yosys = str(Path(shutil.which(self.yosys) or self.yosys).resolve())
        # SBY uses PATH for its own Yosys/ABC invocations.
        self.environment['PATH'] = str(Path(self.yosys).resolve().parent) + os.pathsep + os.environ.get('PATH', '')
        ric3 = shutil.which('rIC3', path=self.environment['PATH'])
        if self.engine == 'auto':
            self.engine = RIC3_ENGINE if ric3 else 'abc pdr'
        if self.engine == RIC3_ENGINE and not ric3:
            raise ValueError('rIC3 is not installed; select auto or abc pdr')
        self.settings = dict(sby_engine=self.engine, timeout=self.timeout,
                             proof_timeout=self.proof_timeout, depth=self.depth, jobs=self.jobs,
                             lec_config=self.lec_config, eqy_amendments=str(self.eqy_amendments)
                             if self.eqy_amendments else None,
                             partitioning='native_eqy')
        print('Agent 4: proof engine ' + self.engine, flush=True)
        if self.frontend == 'auto':
            probe = self.command('frontend', [self.yosys, '-Q', '-T', '-p', 'help read_slang'], 15)
            log = Path(probe['log']).read_text()
            if not probe['return_code'] and not probe['timed_out'] and 'No such command' not in log:
                self.frontend = 'slang_builtin'
            else:
                probe = self.command('frontend_plugin', [self.yosys, '-Q', '-T', '-p',
                                                        'plugin -i slang; help read_slang'], 15)
                self.frontend = 'slang' if not probe['return_code'] and not probe['timed_out'] else 'verilog'
        if self.frontend not in ('verilog', 'slang', 'slang_builtin'):
            raise ValueError('Unsupported SystemVerilog frontend')
        self.stage = 'formal'
        (self.directory / 'proof.eqy').write_text(self.configuration(rtl, selected))
        command = [self.eqy, '--yosys', self.yosys, '--keep-going', '-d', 'eqy_work']
        if self.jobs is not None:
            command += ['-j', str(self.jobs)]
        if self.preflight_only:
            command.append('--setup')
        self.execution = self.command('eqy', command + ['proof.eqy'], self.timeout)
        self.execution['setup_only'] = self.preflight_only
        atomic_json(self.directory / 'eqy_execution.json', self.execution)
        # Ensure native matching was given the complete same external interface.
        # This is a result guard, not a separate elaboration or matching pass.
        gold_design = read_json(self.directory / 'gold.json')['modules'][self.top_module]
        gate_design = read_json(self.directory / 'gate.json')['modules'][self.top_module]
        gold, gate = gold_design['ports'], gate_design['ports']
        def interface(ports):
            return {n: (p['direction'], len(p['bits']), p.get('offset', 0), p.get('upto', 0))
                    for n, p in ports.items()}
        if interface(gold) != interface(gate) or not any(p['direction'] == 'output' for p in gold.values()):
            raise ValueError('Designs must expose the same complete interface with observable outputs')
        coverage = proof_coverage(self.directory / 'eqy_work', gold_design, gate_design)
        atomic_json(self.directory / 'coverage.json', coverage)
        self.formal = classify_proof(self.directory / 'eqy_work', self.execution, gold, coverage)
        return self.formal['verdict'], self.formal['reason']

    def run(self):
        started = time.monotonic()
        self.reference, self.backend, self.execution, self.formal = {}, {}, {}, {}
        self.settings = {}
        self.stage = 'inputs'
        root = Path(self.report_root).resolve() if self.report_root else Path(__file__).resolve().parents[2] / 'shared/lec_runs'
        root.mkdir(parents=True, exist_ok=True)
        run_dir = Path(tempfile.mkdtemp(prefix=datetime.now(timezone.utc).strftime('%Y-%m-%d_%H-%M-%S_'), dir=str(root)))
        self.directory = run_dir / 'agent4'
        self.directory.mkdir()
        handlers = {}
        def interrupted(number, frame):
            raise KeyboardInterrupt('Signal ' + str(number))
        if threading.current_thread() is threading.main_thread():
            for number in (signal.SIGTERM, signal.SIGHUP):
                handlers[number] = signal.signal(number, interrupted)
        try:
            print('Agent 4: native EQY equivalence; evidence: ' + str(self.directory), flush=True)
            verdict, message = self.execute()
            classification = (None if verdict == 'PASS' else 'LOGIC_EQUIVALENCE_FAILURE' if verdict == 'FAIL' else
                              'AGENT4_TIMEOUT' if self.formal['timed_out'] else
                              'AGENT4_TOOL_ERROR' if self.formal['tool_error'] else 'AGENT4_PROOF_INCOMPLETE')
        except Exception as error:
            verdict, message = 'INCONCLUSIVE', str(error)
            classification = 'AGENT4_TIMEOUT' if self.execution.get('timed_out') else 'AGENT4_TOOL_ERROR'
        except KeyboardInterrupt as error:
            verdict, message, classification = 'INCONCLUSIVE', str(error) or 'Interrupted', 'AGENT4_INTERRUPTED'
        finally:
            for number, handler in handlers.items():
                signal.signal(number, handler)
        equivalent = verdict == 'PASS'
        report = dict(schema_version=2, agent='Agent 4 - Logic Equivalence Check',
            mode='system' if self.system else 'standalone', status=verdict, verdict=verdict,
            equivalence={'PASS': 'EQUIVALENT', 'FAIL': 'NOT_EQUIVALENT'}.get(verdict, 'INCONCLUSIVE'),
            failure_classification=classification, failure_stage=None if equivalent else self.stage,
            failure_detail=None if equivalent else message, top_module=self.top_module,
            reference=self.reference, implementation=self.backend,
            rtl_files=self.reference.get('rtl_files', []), rtl_files_checked=len(self.reference.get('rtl_files', [])),
            netlist=next(iter(self.backend.get('netlist_files', [])), None), libraries=self.backend.get('libraries', []),
            formal=dict(self.formal, verdict=verdict, reason=message), execution=self.execution,
            settings=self.settings,
            formal_invoked=bool(self.execution) and not self.preflight_only,
            semantics=dict(partitioning=self.settings.get('partitioning', 'native_eqy') + '; every emitted obligation required',
                           clock_reset='Native clk2fflogic; original reset logic and initializers preserved; no imposed reset',
                           unknowns='Native EQY gold-X synthesis dont-care semantics'),
            report_directory=str(self.directory), eqy_work_directory=str(self.directory / 'eqy_work'),
            runtime_seconds=round(time.monotonic() - started, 3),
            ready_for_backend_implementation=equivalent, allow_physical_design=equivalent,
            verification_readiness='READY_FOR_BACKEND_IMPLEMENTATION' if equivalent else 'BLOCKED_AGENT4',
            frontend_rtl_modified=False, agents123_rerun=False, agent5_executed=False,
            backend_implementation_executed=False, exit_code=0 if equivalent else 1,
            details=dict(equivalent=True if equivalent else False if verdict == 'FAIL' else None,
                         errors=[] if equivalent else [message]))
        report['artifacts'] = {name: str(self.directory / name) for name in
                               ('proof.eqy', 'eqy.log', 'eqy_execution.json', 'coverage.json', 'lec_config.json',
                                'amendments.eqy') if (self.directory / name).is_file()}
        atomic_json(self.directory / 'lec_report.json', report)
        atomic_json(self.directory / 'verdict.json', dict(verdict=verdict, reason=message,
                    failure_classification=classification, report=str(self.directory / 'lec_report.json')))
        atomic_json(self.directory / 'report.json', dict(schema_version=1, run_id=run_dir.name, agent='agent4',
                    status=verdict, exit_code=report['exit_code'], artifacts={'lec_report.json': str(self.directory / 'lec_report.json')}))
        atomic_json(run_dir / 'run.json', dict(schema_version=1, run_id=run_dir.name,
                    mode='system_lec' if self.system else 'lec', requested_stages=['agent4'],
                    verification_scope='formal_logic_equivalence', inputs=[str(p) for p in self.inputs]))
        atomic_json(run_dir / 'summary.json', dict(overall_status=verdict, execution_completed=True,
                    execution_succeeded=equivalent, stages={'agent4': report}))
        if self.system:
            atomic_json(self.directory / 'system_report.json', report)
            atomic_json(run_dir / 'system_lec_report.json', report)
        print('Agent 4: {} — {}\nReport: {}'.format(verdict, message, self.directory / 'lec_report.json'), flush=True)
        return report


class SystemLECAgent(LEC_Agent):
    """Keep the pipeline's argument and report adapter."""
    def __init__(self, args):
        options = vars(args).copy()
        options['rtl_path'] = options.pop('inputs')
        options['libraries'] = options.pop('library')
        options['include_dirs'] = options.pop('include_dir')
        options['rtl_files'] = options.pop('rtl_file')
        super().__init__(**options)


def parser():
    result = argparse.ArgumentParser(description=__doc__)
    result.add_argument('inputs', nargs='+', help='RTL files, RTL directory, or pipeline source manifest')
    result.add_argument('--system', action='store_true')
    result.add_argument('--validation-run')
    result.add_argument('--netlist', action='append', help='Mapped netlist; repeat for multiple files')
    result.add_argument('--lec-handoff', help='Pipeline JSON netlist/Liberty handoff')
    result.add_argument('--top', dest='top_module', help='Design top (or manifest top_module)')
    result.add_argument('--implementation-top')
    result.add_argument('--library', action='append', default=[], help='Functional Liberty library; repeat as needed')
    result.add_argument('--include-dir', action='append', default=[])
    result.add_argument('--rtl-file', action='append', default=[], help='Ordered explicit RTL sources')
    result.add_argument('--report-root')
    result.add_argument('--timeout', type=int, default=1200, help='EQY wall timeout including loading and proof')
    result.add_argument('--proof-timeout', type=int, help='Per-partition SBY timeout; defaults to --timeout')
    result.add_argument('--lec-config', help='Agent 4 JSON run settings; overrides CLI settings (or AGENT4_LEC_CONFIG)')
    result.add_argument('--eqy-amendments', help='Optional native EQY matching and partition rules')
    result.add_argument('--depth', type=int, default=20)
    result.add_argument('--jobs', '--eqy-jobs', type=int, help='Native EQY worker count')
    result.add_argument('--heartbeat-seconds', type=float, default=30)
    result.add_argument('--eqy', default='eqy')
    result.add_argument('--yosys', default='yosys')
    result.add_argument('--sv-frontend', choices=('auto', 'verilog', 'slang', 'slang_builtin'), default='auto')
    result.add_argument('--strategy', choices=('auto', 'sby'), default='sby', help='Pipeline alias; both use one SBY strategy')
    result.add_argument('--sby-engine', choices=ENGINES, default='auto',
                        help='auto prefers rIC3 when installed, otherwise ABC PDR')
    result.add_argument('--preflight-only', action='store_true', help='EQY setup only; always INCONCLUSIVE')
    return result


def main(argv=None):
    return SystemLECAgent(parser().parse_args(argv)).run()['exit_code']


def system_main(argv=None):
    return main(argv)


if __name__ == '__main__':
    raise SystemExit(main())
