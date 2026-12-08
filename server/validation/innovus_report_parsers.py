"""Conservative production Innovus text adapters. No EDA tools or file writes.

PASS is scoped to recognized imported evidence, never independent signoff.
Report roles are explicit metadata, not filename heuristics.
"""
import hashlib
import html
import math
import os
import re

NUMBER = r'[-+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][-+]?\d+)?'
ROLES = ('setup', 'hold', 'drc', 'antenna', 'placement', 'pg', 'completion')
MAX_BYTES = 10 * 1024 * 1024


def finite_number(text):
    value = float(text)
    return value if math.isfinite(value) else None


def evidence(source, lines, index):
    return {'source': source, 'line': index + 1, 'text': lines[index]}


def check(category, status, reason, ev, metrics=None, gating=True, **extra):
    row = {'category': category, 'status': status, 'reason': reason,
           'origin': 'imported_tool_report', 'evidence': ev,
           'metrics': metrics or {}, 'gating': gating,
           'independently_executed': False}
    row.update(extra)
    return row


def timing_checks(source, lines, command, hint):
    starts = [(i, m) for i, line in enumerate(lines)
              for m in [re.match(r'^\s*Path\s+(\d+):\s*(MET|VIOLATED)\b(.*)', line, re.I)] if m]
    early = bool(re.search(r'(?:^|\s)-early\b|-delay_type\s+min\b', command))
    default = 'hold' if early else 'setup' if 'report_timing' in command else hint
    paths = {'setup': [], 'hold': []}
    unknown = []
    for pos, (start, match) in enumerate(starts):
        end = starts[pos+1][0] if pos+1 < len(starts) else len(lines)
        block = lines[start:end]
        desc = match[3].lower()
        kind = ('hold' if re.search(r'\bhold\b|\bearly\b', desc) else
                'setup' if re.search(r'\bsetup\b|\blate\b', desc) else default)
        slacks = [(start+j, m[1]) for j, line in enumerate(block)
                  for m in [re.search(r'\bSlack(?:\s+Time)?\s*(?:\((?:MET|VIOLATED)\))?\s*[:=]?\s*(' + NUMBER + r')\s*$', line, re.I)] if m]
        complete = (len(slacks) == 1 and
                    all(any(re.match(r'^\s*' + field + r':\s*\S', line) for line in block)
                        for field in ('Endpoint', 'Beginpoint', 'Analysis View')) and
                    sum(bool(re.match(r'^\s*\+-[-+]+\+\s*$', lines[i]))
                        for i in range(slacks[0][0]+1, end)) >= 2 and
                    bool(block) and bool(re.match(r'^\s*\+-[-+]+\+\s*$', next((l for l in reversed(block) if l.strip()), ''))))
        slack = finite_number(slacks[0][1]) if len(slacks) == 1 else None
        complete = complete and slack is not None
        failed = match[2].upper() == 'VIOLATED' or any(finite_number(s) is not None and finite_number(s) < 0 for _, s in slacks)
        ev = [evidence(source, lines, start)] + [evidence(source, lines, i) for i, _ in slacks]
        metadata = {}
        for field in ('Endpoint', 'Beginpoint', 'Analysis View', 'Path Groups'):
            for offset, line in enumerate(block):
                m = re.match(r'^\s*' + field + r':\s*(.*)', line)
                if m:
                    metadata[field] = m[1].strip()
                    ev.append(evidence(source, lines, start+offset))
                    break
        row = {'number': int(match[1]), 'reported_status': match[2].upper(),
               'description': match[3].strip(), 'slack': slack,
               'slack_text': slacks[0][1] if len(slacks) == 1 else None,
               'status': 'FAIL' if failed else 'PASS' if complete else 'INCOMPLETE',
               'complete_supported_block': complete, 'evidence': ev, 'path_information': metadata}
        if kind in paths:
            paths[kind].append(row)
        else:
            unknown.append(row)
    results = []
    for kind, rows in paths.items():
        if not rows and kind != default:
            continue
        failed = any(r['status'] == 'FAIL' for r in rows)
        numbers = [r['number'] for r in rows]
        complete = bool(rows) and all(r['complete_supported_block'] for r in rows)
        complete = complete and numbers == list(range(1, len(numbers)+1))
        results.append(check(kind, 'FAIL' if failed else 'PASS' if complete else 'INCOMPLETE',
                             'A reported timing violation is present.' if failed else
                             'Displayed timing blocks are MET; full timing coverage is not established.' if complete else
                             'Timing report lacks complete supported path blocks.',
                             [e for r in rows for e in r['evidence']],
                             {'displayed_paths': len(rows),
                              'displayed_violations': sum(r['status'] == 'FAIL' for r in rows),
                              'minimum_displayed_slack': min(r['slack'] for r in rows if r['slack'] is not None)
                              if any(r['slack'] is not None for r in rows) else None,
                              'units': 'report_units_not_independently_confirmed'}, paths=rows))
    for row in unknown:
        results.append(check('timing_unclassified', row['status'],
                             'Path type is not established; cannot satisfy setup or hold.', row['evidence'], paths=[row]))
    return results


def summary_snapshots(source, lines):
    """Preserve stage-unbound QoR history; never let it satisfy final timing."""
    rows, current = [], None
    for i, line in enumerate(lines):
        mode = re.search(r'\|\s*(Setup|Hold) mode\s*\|(.*)', line, re.I)
        if mode:
            current = {'mode': mode[1].lower(), 'path_groups': [s.strip() for s in mode[2].split('|') if s.strip()],
                       'metrics': {}, 'evidence': [evidence(source, lines, i)]}
            rows.append(current)
        metric = re.search(r'\|\s*(WNS|TNS)\s*\(([^)]+)\)\s*:\s*\|(.*)', line, re.I)
        count = re.search(r'\|\s*(Violating Paths|All Paths)\s*:\s*\|(.*)', line, re.I)
        if current and (metric or count):
            key = metric[1].lower() if metric else count[1].lower().replace(' ', '_')
            raw = metric[3] if metric else count[2]
            values = [s.strip() for s in raw.split('|') if s.strip()]
            if values and all(re.fullmatch(NUMBER, s) and finite_number(s) is not None for s in values):
                current['metrics'][key] = [finite_number(s) for s in values]
                if metric:
                    current['metrics']['units'] = metric[2]
                current['evidence'].append(evidence(source, lines, i))
    results = []
    for row in rows:
        m = row['metrics']
        failed = any(v < 0 for k in ('wns', 'tns') for v in m.get(k, [])) or any(v > 0 for v in m.get('violating_paths', []))
        complete = all(k in m and len(m[k]) == len(row['path_groups']) for k in ('wns', 'tns', 'violating_paths'))
        complete = complete and all(v >= 0 and v.is_integer() for v in m.get('violating_paths', []))
        results.append(check('timing_summary', 'FAIL' if failed else 'PASS' if complete else 'INCOMPLETE',
                             'QoR snapshot retained as history; final-stage association is not established.',
                             row['evidence'], m, gating=False, mode=row['mode'], path_groups=row['path_groups'],
                             scope='historical_or_stage_unconfirmed'))
    return results


def parse_report(path, expected_top=None, role=None):
    source = os.path.abspath(str(path))
    result = {'source': source, 'role_hint': role, 'checks': [], 'status': 'UNSUPPORTED',
              'design_association': 'UNCONFIRMED', 'reason': '', 'sha256': None}
    def unsupported(reason):
        result['reason'] = reason
        if role:
            result['checks'].append(check(role, 'INCOMPLETE', reason, []))
        return result
    if role is not None and role not in ROLES:
        result.update(status='ERROR', reason='Unknown explicit report role: ' + str(role))
        return result
    try:
        with open(source, 'rb') as handle:
            raw = handle.read(MAX_BYTES + 1)
        result['bytes_read'] = len(raw)
        if len(raw) > MAX_BYTES:
            return unsupported('Text-analysis limit exceeded; evidence is not established.')
        result['sha256'] = hashlib.sha256(raw).hexdigest()
        if not raw.strip() or b'\x00' in raw:
            return unsupported('Empty or binary report; no passing evidence.')
        text = raw.decode('utf-8')
    except UnicodeDecodeError:
        return unsupported('Unsupported text encoding; no passing evidence.')
    except OSError as exc:
        result.update(status='ERROR', reason=str(exc))
        return result
    lines = text.splitlines()
    checks = result['checks']
    designs = []
    for i, line in enumerate(lines):
        m = re.match(r'^\s*#?\s*(?:Design|Module):\s*([\w$\\.\[\]/-]+)\s*$', line)
        h = re.search(r'Design:\s*.*?<TD[^>]*>\s*([^<\s]+)', line, re.I)
        if m or h:
            designs.append(((m or h)[1], evidence(source, lines, i)))
    if designs:
        result['design_association'] = 'TOP_NAME_MATCH_ONLY' if expected_top and all(n == expected_top for n, _ in designs) else 'UNCONFIRMED'
        if expected_top and any(n != expected_top for n, _ in designs):
            result.update(status='ERROR', reason='Report design name does not match the selected netlist top.',
                          design_association='MISMATCH')
            checks.append(check('association', 'FAIL', result['reason'], [ev for _, ev in designs]))
            return result
    command = '\n'.join(line for line in lines[:30] if re.match(r'^\s*#\s*Command:', line))
    has_paths = any(re.match(r'^\s*Path\s+\d+:', line) for line in lines)
    completion = [(i, line) for i, line in enumerate(lines) if re.match(r'^\s*INFO:\s*Innovus flow finished\s*$', line)]
    is_log = bool(completion) or (not command and any('WNS (ns)' in line or '**ERROR:' in line for line in lines))
    native_timing = 'report_timing' in command or (has_paths and not is_log)
    if native_timing or role in ('setup', 'hold'):
        checks.extend(timing_checks(source, lines, command, role))
    checks.extend(summary_snapshots(source, lines))

    # DRC needs a DRC context; a generic zero-violations sentence is insufficient.
    drc_context = bool(re.search(r'\bverify_drc\b|\bverifyGeometry\b', command, re.I) or
                       re.search(r'No DRC violations|^\s*(?:Total\s+)?DRC (?:violations|errors)\s*[:=]', text, re.I | re.M))
    if (drc_context and not is_log) or role == 'drc':
        counts, ev, details = [], [], []
        for i, line in enumerate(lines):
            m = re.match(r'^\s*(?:Total Violations\s*:\s*(\d+)\s+Viols\.|(?:Total\s+)?DRC (?:violations|errors)\s*[:=]\s*(\d+))\s*$', line, re.I)
            if m:
                counts.append(int(m[1] or m[2])); ev.append(evidence(source, lines, i))
            if re.match(r'^\s*No DRC violations were found\s*$', line, re.I):
                counts.append(0); ev.append(evidence(source, lines, i))
            if re.match(r'^\s*(?:SPACING|SHORT|WIDTH|ENCLOSURE|MIN\w*)\s*:', line, re.I):
                detail = {'rule': line.strip(), 'evidence': [evidence(source, lines, i)]}
                if i+1 < len(lines) and re.match(r'^\s*Bounds\s*:', lines[i+1]):
                    detail['evidence'].append(evidence(source, lines, i+1))
                details.append(detail)
        failed = bool(details) or any(n > 0 for n in counts)
        checks.append(check('drc', 'FAIL' if failed else 'PASS' if counts and drc_context else 'INCOMPLETE',
                            'Imported in-design DRC results; no GDS DRC engine was run.', ev + [e for d in details for e in d['evidence']],
                            {'reported_counts': counts, 'violation_details': details}))

    antenna_specific = 'process antenna violations' in text.lower() or 'verifyProcessAntenna' in command
    if antenna_specific and not is_log or role == 'antenna':
        counts, ev = [], []
        for i, line in enumerate(lines):
            m = re.match(r'^\s*Total number of process antenna violations\s*:\s*(\d+)\s*$', line, re.I)
            if m:
                counts.append(int(m[1])); ev.append(evidence(source, lines, i))
            if re.match(r'^\s*No Violations Found\s*$', line, re.I) and role == 'antenna' and re.search(r'Generated by:\s*Cadence Innovus', text):
                counts.append(0); ev.append(evidence(source, lines, i))
        checks.append(check('antenna', 'FAIL' if any(n > 0 for n in counts) else 'PASS' if counts else 'INCOMPLETE',
                            'Imported process-antenna assertion; ambiguous clean text requires an explicit role and Innovus header.',
                            ev, {'reported_counts': counts}))

    placed = [(i, int(m[1])) for i, l in enumerate(lines) for m in [re.search(r'Number of Placed Instances\s*=\s*(\d+)', l)] if m]
    unplaced = [(i, int(m[1])) for i, l in enumerate(lines) for m in [re.search(r'Number of Unplaced Instances\s*=\s*(\d+)', l)] if m]
    if placed or unplaced or role == 'placement':
        ev = [evidence(source, lines, i) for i, _ in placed+unplaced]
        density = [{'line': i+1, 'text': l.strip()} for i, l in enumerate(lines) if 'Placement Density' in l]
        status = 'FAIL' if any(n > 0 for _, n in unplaced) else 'PASS' if placed and unplaced else 'INCOMPLETE'
        checks.append(check('placement', status, 'Imported placement counts; density definitions are preserved without an invented limit.',
                            ev, {'placed_counts': [n for _, n in placed], 'unplaced_counts': [n for _, n in unplaced], 'density': density}))

    # A checkDesign overview caption is not a standalone PG detail report.
    # Preserve its known diagnostic counts separately, including any real failures.
    pg_labels = {'floating power ground terms',
                 'power/ground pins connected to non power/ground net',
                 'power pin connected to ground net', 'ground pin connected to power net'}
    for start, line in enumerate(lines):
        if '<caption' not in line.lower() or not re.search(r'Power/Ground Pin Connectivity', line, re.I):
            continue
        end = next((i+1 for i in range(start, len(lines)) if '</table>' in lines[i].lower()), len(lines))
        section = '\n'.join(lines[start:end])
        cells = [(html.unescape(re.sub(r'<[^>]+>', '', m[1])).strip(),
                  start + section[:m.start()].count('\n'))
                 for m in re.finditer(r'<TD[^>]*>(.*?)</TD>', section, re.I | re.S)]
        metrics, ev = {}, []
        for pos, (label, index) in enumerate(cells[:-1]):
            label = re.sub(r'\s+', ' ', label).lower()
            value, value_line = cells[pos+1]
            if label in pg_labels and re.fullmatch(r'\d+', value):
                metrics.setdefault(label, []).append(int(value))
                ev.extend([evidence(source, lines, index), evidence(source, lines, value_line)])
        failed = any(n > 0 for counts in metrics.values() for n in counts)
        checks.append(check('pg_summary_diagnostics', 'FAIL' if failed else 'PASS' if set(metrics) == pg_labels else 'INCOMPLETE',
                            'Overview diagnostic counts; these do not replace the dedicated PG error/warning result.',
                            ev, metrics))
    pg_detail_heading = any(re.search(r'<H3[^>]*>\s*Power/Ground pin connectivity\s*</H3>', line, re.I) or
                            re.match(r'^\s*Power/Ground pin connectivity\s*$', line, re.I) for line in lines)
    if pg_detail_heading or role == 'pg':
        summaries = [(i, int(m[1]), int(m[2])) for i, l in enumerate(lines)
                     for m in [re.search(r'Number of error\s*=\s*(\d+)\s*&(?:amp;)?\s*warning\s*=\s*(\d+)', html.unescape(l), re.I)] if m]
        html_complete = '<html' not in text.lower() or '</html>' in text.lower()
        failed = any(e > 0 or w > 0 for _, e, w in summaries)
        checks.append(check('pg', 'FAIL' if failed else 'PASS' if summaries and html_complete else 'INCOMPLETE',
                            'Reported PG errors or warnings require review and fail this imported check; no electrical extraction was executed.',
                            [evidence(source, lines, i) for i, _, _ in summaries],
                            {'error_counts': [e for _, e, _ in summaries], 'warning_counts': [w for _, _, w in summaries]}))

    errors = []
    last_export = max([i for i, l in enumerate(lines)
                       if re.match(r'^\s*(?:INFO:\s*GDS stream-out complete|#{6}Streamout is finished!)\s*$', l)] or [-1])
    for i, line in enumerate(lines):
        if re.match(r'^\s*(?:\*\*)?(?:ERROR|FATAL)(?:\s*[:\[]|\s+-)', line, re.I):
            ancillary = (i > last_export >= 0 and re.match(r'^\s*\*\*ERROR:\s*\(IMPSYT-8100\):\s*Wrong option for setDrawView\.', line))
            checks.append(check('backend_errors', 'REVIEW' if ancillary else 'FAIL',
                                'Post-export graphics-only error retained for review.' if ancillary else 'Backend reports a serious error.',
                                [evidence(source, lines, i)] + ([evidence(source, lines, last_export)] if ancillary else []),
                                gating=not bool(ancillary)))
            if not ancillary:
                errors.append(i)
        elif re.match(r'^\s*(?:\*\*)?WARN(?:ING)?:.*\b(?:verify_drc|verifyProcessAntenna|streamOut|saveNetlist|defOut|report_timing|checkDesign)\b.*\bfailed\b', line, re.I):
            checks.append(check('backend_errors', 'FAIL', 'A backend warning reports failure to execute a required implementation/check command.',
                                [evidence(source, lines, i)]))
            errors.append(i)
    if is_log or role == 'completion':
        checks.append(check('completion', 'FAIL' if errors else 'PASS' if completion else 'INCOMPLETE',
                            'Imported flow-finished marker; does not prove zero unrouted nets or physical signoff.',
                            [evidence(source, lines, i) for i, _ in completion],
                            {'completion_markers': len(completion), 'serious_errors': len(errors)}))

    # Retain production's narrow assertion/failure patterns as supplemental evidence.
    for i, line in enumerate(lines):
        m = re.match(r'^\s*(Unresolved References|Undriven .*?|Multidriven .*?)\s+(\d+)\s*$', line, re.I)
        if m:
            checks.append(check('netlist_evidence', 'FAIL' if int(m[2]) else 'PASS', m[1], [evidence(source, lines, i)], {'count': int(m[2])}))
        m = re.match(r'^\s*(?:Total\s+)?Unconstrained paths\s*[:=]\s*(\d+)\s*$', line, re.I)
        if m:
            checks.append(check('unconstrained', 'FAIL' if int(m[1]) else 'PASS', 'Imported unconstrained-path count.', [evidence(source, lines, i)], {'count': int(m[1])}))
        m = re.match(r'^\s*LVS\s*[:=]\s*(PASS|FAIL)\s*$', line, re.I)
        if m:
            checks.append(check('lvs_assertion', m[1].upper(), 'External LVS assertion only; no extraction/comparison or completeness established.', [evidence(source, lines, i)]))
        m = re.match(r'^\s*\|[^|]+\|\s*(Error|Fatal)\s*\|\s*(\d+)\|', line, re.I)
        if m:
            checks.append(check('backend_errors', 'FAIL' if int(m[2]) else 'PASS', 'Imported message-table count.', [evidence(source, lines, i)], {'count': int(m[2])}))
        # Legacy numeric slack remains a fatal condition even when a native
        # header is present but the path-block adapter cannot establish coverage.
        m = re.search(r'\bslack\s*(?:\((?:MET|VIOLATED)\))?\s*[:=]*\s*(' + NUMBER + r')\b', line, re.I)
        p = re.match(r'^\s*Path\s+\d+:\s*(MET|VIOLATED)\b', line, re.I) if not native_timing else None
        if m or p:
            number = finite_number(m[1]) if m else None
            failed = ((number is not None and number < 0) or
                      bool(m and re.search(r'slack\s*\(VIOLATED\)', m[0], re.I)) or
                      bool(p and p[1].upper() == 'VIOLATED'))
            checks.append(check('timing_unclassified', 'FAIL' if failed else 'INCOMPLETE' if m and number is None else 'PASS',
                                'Unclassified timing assertion cannot satisfy setup/hold requirements.', [evidence(source, lines, i)],
                                gating=not is_log, scope='historical_or_stage_unconfirmed' if is_log else 'unclassified_assertion'))
    if role and not any(c['category'] == role for c in checks):
        checks.append(check(role, 'INCOMPLETE', 'Content does not establish the explicitly declared report role.', []))
    if any(c['category'] == 'backend_errors' and c['gating'] and c['status'] == 'FAIL' for c in checks):
        for row in checks:
            if row['category'] == 'completion':
                row.update(status='FAIL', reason='Flow marker cannot override reported backend errors.')
    if any(c['gating'] and c['status'] == 'FAIL' for c in checks):
        result['status'] = 'FAIL'
    elif any(c['gating'] and c['status'] == 'INCOMPLETE' for c in checks):
        result['status'] = 'INCOMPLETE'
    elif checks:
        result['status'] = 'PARSED'
    else:
        result['reason'] = 'No supported result statements; no passing evidence inferred.'
    return result
