"""Read-only validation of backend physical-check receipts in the report handoff.

A receipt binds native reports and the existing Tcl build configuration to the
actual final artifact bytes. Agent 5 never launches an EDA executable.
"""
import hashlib
import json
import re
from pathlib import Path
from innovus_report_parsers import parse_report

RECEIPT = 'physical_checks.json'
DRC_SCOPE = 'innovus_verify_drc_loaded_technology_rules'


def fingerprint(path):
    path = Path(path).resolve()
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(block)
    return {'path': str(path), 'sha256': digest.hexdigest()}


def verify_file(record, expected=None):
    if not isinstance(record, dict) or not record.get('path') or not record.get('sha256'):
        raise ValueError('Missing artifact path or SHA-256')
    if expected is not None and Path(record['path']).resolve() != Path(expected).resolve():
        raise ValueError('Artifact path mismatch: {} (selected {})'.format(record['path'], expected))
    if fingerprint(record['path']) != record:
        raise ValueError('Stale or mismatched artifact SHA-256: ' + record['path'])
    return record['path']


def build_configuration(build):
    """Read requirements from current backend Tcl, never infer views from reports."""
    build = Path(build).resolve()
    implementation = build / 'tcl/run_innovus.tcl'
    mmmc = build / 'tcl/mmmc.tcl'
    text = implementation.read_text()
    timing = mmmc.read_text()
    views = {}
    assignments = re.findall(r'^\s*set_analysis_view\s+([^\n]+)', timing, re.M)
    if len(assignments) != 1:
        raise ValueError('Expected one unambiguous set_analysis_view in ' + str(mmmc))
    for mode in ('setup', 'hold'):
        match = re.search(r'-' + mode + r'\s+\{([^}]+)\}', assignments[0])
        if not match or not re.fullmatch(r'[\w.\s-]+', match[1]):
            raise ValueError('Missing or unsupported required {} views: {}'.format(mode, mmmc))
        views[mode] = match[1].split()
    top = re.search(r'^set TOP\s+\{([\w$]+)\}', text, re.M)
    if not top:
        raise ValueError('Missing backend top cell: ' + str(implementation))
    mapping = {}
    for net, pin in re.findall(r'^\s*globalNetConnect\s+(\S+)\s+-type pgpin -pin (\S+) -inst \*\s*$', text, re.M):
        if pin in mapping and mapping[pin] != net:
            raise ValueError('Conflicting power/ground mapping: ' + pin)
        mapping[pin] = net
    if not mapping:
        raise ValueError('Missing power/ground mapping: ' + str(implementation))
    files = [implementation, mmmc]
    original = re.search(r'^set OUTDIR\s+\{([^}]+)\}', text, re.M)
    # Bind local SDC and PDK timing inputs; resolve archived build-local paths
    # through OUTDIR without guessing between other builds.
    for match in re.finditer(r'-(?:sdc_files|timing)\s+\{([^}]+)\}', timing):
        for raw in match[1].split():
            path = Path(raw)
            if original:
                try:
                    path = build / path.relative_to(original[1])
                except ValueError:
                    pass
            files.append(path)
    summary = build / 'setup_summary.txt'
    if summary.is_file():
        files.append(summary)
        lefs = re.search(r'^LEFs\s*:\s*(.+)$', summary.read_text(), re.M)
        if lefs:
            files.extend(Path(raw.strip()) for raw in lefs[1].split(','))
    return {'files': [fingerprint(p) for p in dict.fromkeys(files)],
            'required_views': views, 'top': top[1], 'pg_mapping': mapping,
            'required_drc_scope': DRC_SCOPE,
            'drc_unfiltered_command': bool(re.search(
                r'(?:^|\{)\s*verify_drc(?:\s+-report\s+\S+)?\s*(?:\}|$)', text, re.M)),
            'drc_mode_commands': re.findall(r'^\s*(set_verify_drc_mode[^\n]+)', text, re.M)}


def failure(reason, path=None):
    return {'status': 'FAIL', 'pass': False, 'required': True,
            'reason': str(reason), 'evidence_path': str(path) if path else None}


def complete_details(results):
    results['DRC'].setdefault('rule_scope', None)
    results['DRC'].setdefault('violation_count', None)
    for mode in ('setup', 'hold'):
        results['STA'].setdefault(mode, failure(results['STA']['reason'], results['STA'].get('evidence_path')))
    return results


def validate_physical_checks(receipt, gds, netlist, top, layout_top, require_lvs_final=False):
    results = {name: failure('Missing backend final-build physical-check receipt', receipt)
               for name in ('DRC', 'LVS', 'STA')}
    if receipt is None:
        return complete_details(results)
    try:
        data = json.loads(Path(receipt).read_text())
        if not isinstance(data, dict):
            raise ValueError('Backend physical-check receipt must be an object')
        if data.get('schema') != 'backend_physical_checks_v1':
            raise ValueError('Unsupported backend physical-check receipt schema')
        config = build_configuration(data['build_directory'])
        if data['configuration'] != config:
            raise ValueError('Stale or mismatched backend build configuration')
        if config['top'] != top or config['top'] != layout_top:
            raise ValueError('Backend, reference-netlist, and layout top cell mismatch')
    except (OSError, ValueError, KeyError, TypeError) as exc:
        return complete_details({k: failure(exc, receipt) for k in results})
    for name in results:
        row = data.get('checks', {}).get(name, {}) if isinstance(data.get('checks'), dict) else {}
        if not isinstance(row, dict):
            results[name] = failure('Malformed backend check record', receipt)
            continue
        path = row['report'].get('path', receipt) if isinstance(row.get('report'), dict) else receipt
        try:
            # Each check independently verifies the bytes it claims to have checked.
            verify_file(row.get('gds'), gds)
            if name in ('STA', 'LVS'):
                if not netlist:
                    raise ValueError('Backend intended reference netlist is required')
                verify_file(row.get('reference_netlist'), netlist)
            if row.get('blockers'):
                raise ValueError('; '.join(row['blockers']))
            if row.get('stage') != 'final_postroute':
                raise ValueError('Evidence is not for the final post-route layout')
            if name == 'STA':
                details = {}
                for mode in ('setup', 'hold'):
                    reports = row.get(mode, [])
                    parsed, problems = [], []
                    for record in reports:
                        try:
                            source = verify_file(record)
                            report = parse_report(source, expected_top=top, role=mode)
                            if report['status'] in ('FAIL', 'ERROR'):
                                problems.append('{} report failed: {}'.format(mode, source))
                            parsed.extend(c for c in report['checks'] if c['category'] == mode)
                        except (OSError, ValueError, KeyError, TypeError) as exc:
                            problems.append(str(exc))
                    paths = [p for c in parsed for p in c.get('paths', [])]
                    seen = {p['path_information'].get('Analysis View') for p in paths}
                    required = config['required_views'][mode]
                    good = bool(parsed) and not problems and all(c['status'] == 'PASS' for c in parsed)
                    good = good and set(required) <= seen and seen <= set(required)
                    details[mode] = {'status': 'PASS' if good else 'FAIL', 'required_views': required,
                                     'observed_views': sorted(v for v in seen if v), 'reports': reports,
                                     'checks': parsed, 'reason': '' if good else '; '.join(problems + [
                                         'Missing, incomplete, violated or mismatched required analysis-view evidence']),
                                     'evidence_paths': [r.get('path') for r in reports if isinstance(r, dict)]}
                # Retain both modes even when one fails.
                results[name] = {'status': 'PASS' if all(d['status'] == 'PASS' for d in details.values()) else 'FAIL',
                                 'required': True, 'setup': details['setup'], 'hold': details['hold'],
                                 'reason': '; '.join(k + ': ' + d['reason'] for k, d in details.items() if d['status'] == 'FAIL'),
                                 'evidence_path': str(receipt)}
            elif name == 'DRC':
                source = verify_file(row.get('report'))
                report = parse_report(source, expected_top=top, role='drc')
                checks = [c for c in report['checks'] if c['category'] == 'drc']
                counts = [n for c in checks for n in c['metrics'].get('reported_counts', [])]
                scope = row.get('rule_scope')
                good = (scope == config['required_drc_scope'] and not config['drc_mode_commands'] and config['drc_unfiltered_command'] and counts and
                        report['status'] == 'PARSED' and all(c['status'] == 'PASS' for c in checks))
                results[name] = {'status': 'PASS' if good else 'FAIL', 'required': True,
                                 'rule_scope': scope, 'violation_count': max(counts) if counts else None,
                                 'reason': '' if good else 'DRC violations, incomplete report or required rule-scope mismatch',
                                 'evidence_path': source, 'checks': checks}
            else:
                source = verify_file(row.get('report'))
                verify_file(row.get('extracted_netlist'))
                verify_file(row.get('deck'))
                for model in row.get('models', []):
                    verify_file(model)
                if not row.get('models') or row.get('top') != top or row.get('pg_mapping') != config['pg_mapping']:
                    raise ValueError('LVS top, power/ground mapping or standard-cell models missing/mismatched')
                if row.get('tool') != 'netgen' or row.get('returncode') != 0:
                    raise ValueError('Unsupported or unsuccessful LVS comparison tool result')
                extracted = Path(row['extracted_netlist']['path']).read_text()
                if not re.search(r'^\s*\.subckt\s+' + re.escape(top + '_extracted') + r'\s', extracted, re.I | re.M):
                    raise ValueError('Extracted layout top circuit missing: ' + row['extracted_netlist']['path'])
                for key in ('extraction_log', 'comparison_log'):
                    log = verify_file(row.get(key))
                    if re.search(r'black.?box|unresolved|\berror\b|\bfatal\b', Path(log).read_text(), re.I):
                        raise ValueError('Incomplete or failed LVS execution: ' + log)
                if not re.search(r'^\s*[MXRCDQ]\S*\s+\S+', extracted, re.M):
                    raise ValueError('Extracted circuit has no supported devices')
                text = Path(source).read_text()
                if not all(re.search(r'Circuit\s+' + str(i) + r'[^\n]*' + re.escape(cell) + r'(?:[^\w$]|$)', text, re.I) for i, cell in ((1, top + '_extracted'), (2, top))):
                    raise ValueError('LVS report does not identify the checked top circuits')
                finals = list(re.finditer(r'^[ \t]*Final result:[ \t]*(?:\r?\n[ \t]*)?([^\r\n]*)', text, re.M))
                if require_lvs_final or finals:
                    # Native reports can resolve initial symmetries/mismatches.
                    # Only the single, terminal comparison verdict is decisive.
                    if len(finals) != 1 or text[finals[0].end():].strip() not in ('', '.'):
                        raise ValueError('Missing, ambiguous or malformed final LVS result')
                    if not re.search(r'^LVS Done\.\s*$', Path(row['comparison_log']['path']).read_text(), re.M):
                        raise ValueError('Native LVS comparison did not complete')
                    verdict = finals[0][1].strip()
                    if verdict not in ('Circuits match uniquely.', 'Circuits match uniquely',
                                       'Netlists do not match.', 'Netlists do not match',
                                       'Circuits do not match.', 'Circuits do not match'):
                        raise ValueError('Unrecognized final LVS result: ' + verdict)
                    matched = verdict.rstrip('.') == 'Circuits match uniquely'
                    bad = re.search(r'black.?box|unresolved|\berror\b|\bfatal\b', text, re.I)
                else:
                    # Preserve the legacy receipt contract for non-executing callers.
                    matched = bool(re.search(r'^\s*Netlists match uniquely\.?\s*$', text, re.M))
                    bad = re.search(r'do not match|mismatch|failed|unmatched|black.?box|not unique|\berror\b', text, re.I)
                if not matched or bad:
                    raise ValueError('Extracted layout connectivity does not uniquely match reference netlist')
                results[name] = {'status': 'PASS', 'required': True, 'reason': '', 'evidence_path': source,
                                 'top': top, 'pg_mapping': row['pg_mapping'], 'tool': row['tool'],
                                 'extracted_netlist': row['extracted_netlist'], 'reference_netlist': row['reference_netlist']}
            results[name]['pass'] = results[name]['status'] == 'PASS'
        except (OSError, ValueError, KeyError, TypeError) as exc:
            results[name] = failure(exc, path)
            if name == 'DRC':
                results[name]['rule_scope'] = row.get('rule_scope', config['required_drc_scope'])
            if name == 'LVS' and row.get('prerequisites'):
                results[name]['prerequisites'] = row['prerequisites']
    return complete_details(results)
