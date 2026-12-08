"""Backend physical checks; receipts travel through the existing reports handoff.

Only the backend runs tools. Reuse is content-addressed. Legacy Innovus reports
are adopted only with native final-export chronology and final-stage Tcl order.
"""
import datetime
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'validation'))
from physical_evidence import (RECEIPT, DRC_SCOPE, fingerprint, build_configuration,
                               validate_physical_checks)


def tcl_word(value):
    # Braced paths are safe only if these Tcl metacharacters cannot terminate them.
    value = str(value)
    if any(c in value for c in '{}\n\r'):
        raise ValueError('Unsupported Tcl path: ' + value)
    return '{' + value + '}'


def run_tool(command, directory, log, timeout=1800):
    with Path(log).open('w') as stream:
        process = subprocess.run(command, cwd=str(directory), stdout=stream,
                                 stderr=subprocess.STDOUT, timeout=timeout)
    return process.returncode


def native_time(path):
    text = Path(path).read_text()
    match = re.search(r'#\s*Generated on:\s*(.+)', text)
    if not match:
        raise ValueError('Native generation timestamp missing: ' + str(path))
    return datetime.datetime.strptime(match[1].strip(), '%a %b %d %H:%M:%S %Y')


def qualify_legacy(build, report, gds, reference, category, top=None):
    """Fail closed for report files detached from their final backend export."""
    script = (Path(build) / 'tcl/run_innovus.tcl').read_text()
    top = top or build_configuration(build)['top']
    relative = Path(report).name
    # The selected report must actually be emitted by the final implementation Tcl.
    token = relative.replace(top, '${TOP}')
    pos = max(script.rfind(relative), script.rfind(token))
    export = script.rfind('streamOut ')
    if pos < 0 or export <= pos:
        raise ValueError('Report not emitted before final export in backend Tcl: ' + str(report))
    # No routing, placement, fill or ECO may change the layout after this evidence.
    if re.search(r'\b(?:routeDesign|ecoRoute|optDesign|addFiller|deleteFiller|placeDesign|ecoChangeCell|ecoAddRepeater|sroute)\b', script[pos:export]):
        raise ValueError('Layout modified after selected report: ' + str(report))
    from innovus_report_parsers import parse_report
    parsed = parse_report(report, expected_top=top, role=category)
    if parsed['design_association'] != 'TOP_NAME_MATCH_ONLY':
        raise ValueError('Native report design does not match final top: ' + str(report))
    # GDS BGNLIB contains the native export timestamp (not archive filesystem mtime).
    with Path(gds).open('rb') as stream:
        head = stream.read(40)
    import struct
    if len(head) < 34 or head[6:8] != b'\x00\x1c' or head[8:10] != b'\x01\x02':
        raise ValueError('Cannot establish final GDS export timestamp: ' + str(gds))
    stamp = struct.unpack('>6h', head[22:34])
    exported = datetime.datetime(*stamp)
    reported, saved = native_time(report), native_time(reference)
    if not reported <= saved <= exported or exported - reported > datetime.timedelta(minutes=10):
        raise ValueError('Stale or mismatched native final-export chronology: ' + str(report))
    return {'basis': 'native_final_export_chronology_and_tcl_order',
            'reported_at': reported.isoformat(), 'exported_at': exported.isoformat()}


def lvs_prerequisites(pdk, stdcell, reference, mapping):
    pdk = Path(pdk)
    tools = {name: shutil.which(name) for name in ('pegasus', 'magic', 'netgen', 'klayout')}
    deck = pdk / 'libs.tech/netgen' / (pdk.name + '_setup.tcl')
    magicrc = pdk / 'libs.tech/magic' / (pdk.name + '.magicrc')
    model = pdk / 'libs.ref' / stdcell / 'spice' / (stdcell + '.spice')
    blockers = []
    if not tools['magic'] or not tools['netgen']:
        blockers.append('No runnable compatible LVS pair: magic={} netgen={}; Pegasus={} KLayout={}'.format(
            tools['magic'], tools['netgen'], tools['pegasus'], tools['klayout']))
        if tools['pegasus']:
            blockers.append('Pegasus found but no configured PDK Pegasus LVS runset/license checkout evidence; cannot substitute an unverified command')
    for path in (deck, magicrc, model):
        if not path.is_file():
            blockers.append('Required LVS deck/model unavailable: ' + str(path))
    if not reference or not Path(reference).is_file():
        blockers.append('Intended backend reference netlist unavailable: ' + str(reference))
    else:
        text = Path(reference).read_text()
        for net in sorted(set(mapping.values())):
            if not re.search(r'\b(?:input|output|inout|wire|supply0|supply1)\s+(?:wire\s+)?' + re.escape(net) + r'\s*[;,]', text):
                blockers.append('Reference netlist lacks explicit power/ground net or port {}: {}'.format(net, reference))
        for pin, net in mapping.items():
            connections = re.findall(r'\.' + re.escape(pin) + r'\s*\(\s*([^()]+)\)', text)
            if any(value.strip() != net for value in connections):
                blockers.append('Reference power/ground mapping mismatch {} -> {}: {}'.format(pin, net, reference))
    return {'tools': tools, 'license': {'magic_netgen': 'not_required_open_source',
                        'pegasus': 'not_checked_tool_unavailable' if not tools['pegasus'] else 'no_configured_runset_or_license_checkout_evidence'},
            'deck': str(deck), 'magicrc': str(magicrc), 'models': [str(model)], 'blockers': blockers}


def run_lvs(directory, gds, reference, config, prerequisites):
    """Extract all layout devices with Magic; compare against backend reference.

    No black-box or cell-name/instance-count comparison can satisfy this check.
    Native comparison output, extracted circuit and model hashes are retained.
    """
    directory = Path(directory)
    extraction = directory / 'extract.tcl'
    extracted = directory / 'layout.spice'
    top = config['top']
    extraction.write_text('\n'.join([
        'gds read ' + tcl_word(gds), 'load ' + tcl_word(top),
        'select top cell', 'flatten agent5_extracted', 'load agent5_extracted',
        'cellname rename agent5_extracted ' + tcl_word(top + '_extracted'),
        'extract do all', 'extract all', 'ext2spice lvs',
        'ext2spice -o ' + tcl_word(extracted), 'quit -noprompt', '']))
    code = run_tool([prerequisites['tools']['magic'], '-dnull', '-noconsole', '-rcfile',
                     prerequisites['magicrc'], str(extraction)], directory, directory / 'extraction.log')
    if code or not extracted.is_file():
        raise ValueError('Magic extraction failed; see ' + str(directory / 'extraction.log'))
    # Netgen's Verilog reader plus transistor standard-cell models forms the
    # schematic circuit. The PDK deck handles device equivalences, not a copied layout.
    compare = directory / 'compare.tcl'
    report = directory / 'lvs.rpt'
    commands = ['readnet spice ' + tcl_word(extracted) + ' 1']
    commands += ['readnet spice ' + tcl_word(model) + ' 2' for model in prerequisites['models']]
    commands += ['readnet verilog ' + tcl_word(reference) + ' 2',
                 'lvs {1 ' + top + '_extracted} {2 ' + top + '} ' +
                 tcl_word(prerequisites['deck']) + ' ' + tcl_word(report), 'quit', '']
    compare.write_text('\n'.join(commands))
    code = run_tool([prerequisites['tools']['netgen'], '-batch', 'source', str(compare)],
                    directory, directory / 'comparison.log')
    return {'report': fingerprint(report), 'extracted_netlist': fingerprint(extracted),
            'deck': fingerprint(prerequisites['deck']),
            'models': [fingerprint(p) for p in prerequisites['models']],
            'tool': 'netgen', 'returncode': code, 'top': top, 'pg_mapping': config['pg_mapping'],
            'extraction_log': fingerprint(directory / 'extraction.log'),
            'comparison_log': fingerprint(directory / 'comparison.log')}


def prepare_physical_checks(build, gds, reference, pdk, stdcell='sky130_fd_sc_hd', output=None, innovus=None):
    """Called at normal backend completion; output defaults to existing reports/.

    Explicit output supports read-only saved-build verification. It never edits
    source artifacts. Existing valid receipts avoid repeated EDA executions.
    """
    build, gds, reference = Path(build).resolve(), Path(gds).resolve(), Path(reference).resolve()
    output = Path(output).resolve() if output else build / 'reports'
    output.mkdir(parents=True, exist_ok=True)
    receipt = output / RECEIPT
    try:
        config = build_configuration(build)
    except (OSError, ValueError) as exc:
        receipt.write_text(json.dumps({'schema': 'backend_physical_checks_v1',
            'build_directory': str(build), 'configuration': {},
            'checks': {name: {'blockers': [str(exc)]} for name in ('STA', 'DRC', 'LVS')}}, indent=2) + '\n')
        return receipt
    old = {}
    if receipt.is_file():
        try:
            old = json.loads(receipt.read_text())
        except (OSError, ValueError):
            pass
    old_results = validate_physical_checks(str(receipt), str(gds), str(reference), config['top'], config['top'])
    data = {'schema': 'backend_physical_checks_v1', 'build_directory': str(build),
            'configuration': config, 'checks': {}}
    for name in ('STA', 'DRC', 'LVS'):
        if old_results[name]['status'] == 'PASS':
            data['checks'][name] = old['checks'][name]
            continue
        row = {'stage': 'final_postroute', 'gds': {'path': str(gds)},
               'reference_netlist': {'path': str(reference)}}
        data['checks'][name] = row
        try:
            row['gds'] = fingerprint(gds)
            if reference.is_file():
                row['reference_netlist'] = fingerprint(reference)
            elif name != 'DRC':
                raise ValueError('Intended backend reference netlist unavailable: ' + str(reference))
            if name == 'STA':
                for mode in ('setup', 'hold'):
                    paths = [build / 'reports' / ('{}_{}_postroute.rpt'.format(mode, view))
                             for view in config['required_views'][mode]]
                    legacy = build / 'reports' / ('timing_postroute.rpt' if mode == 'setup' else 'hold_postroute.rpt')
                    if len(paths) == 1 and not paths[0].exists():
                        paths = [legacy]
                    row[mode] = []
                    for path in paths:
                        qualify_legacy(build, path, gds, reference, mode, config['top'])
                        row[mode].append(fingerprint(path))
            elif name == 'DRC':
                row['rule_scope'] = config['required_drc_scope']
                if config['drc_mode_commands'] or not config['drc_unfiltered_command']:
                    raise ValueError('Configured DRC mode changes require a scope-aware adapter: ' + str(build / 'tcl/run_innovus.tcl'))
                path = build / 'reports' / (config['top'] + '.geom.rpt')
                try:
                    qualify_legacy(build, path, gds, reference, 'drc', config['top'])
                    row['report'] = fingerprint(path)
                except (OSError, ValueError) as reuse_error:
                    # Restore exactly the final checkpoint. No placement/routing rerun.
                    binary = str(innovus) if innovus else shutil.which('innovus')
                    checkpoint = build / 'db/06_final.enc'
                    if not binary or not Path(binary).is_file() or not checkpoint.exists():
                        raise ValueError('{}; applicable DRC fallback unavailable: Innovus={} checkpoint={}'.format(reuse_error, binary, checkpoint))
                    path = output / 'final_drc.rpt'
                    script = output / 'final_drc.tcl'
                    script.write_text('restoreDesign {} {}\nverify_drc -report {}\nexit\n'.format(
                        tcl_word(checkpoint), tcl_word(config['top']), tcl_word(path)))
                    if run_tool([binary, '-no_gui', '-files', str(script)], output, output / 'final_drc.log'):
                        raise ValueError('Final-checkpoint DRC execution failed: ' + str(output / 'final_drc.log'))
                    row['report'] = fingerprint(path)
            else:
                prerequisites = lvs_prerequisites(pdk, stdcell, reference, config['pg_mapping'])
                row['prerequisites'] = prerequisites
                if prerequisites['blockers']:
                    row['blockers'] = prerequisites['blockers']
                else:
                    work = output / 'lvs'
                    work.mkdir(exist_ok=True)
                    row.update(run_lvs(work, gds, reference, config, prerequisites))
        except (OSError, ValueError, subprocess.SubprocessError) as exc:
            row['blockers'] = [str(exc)]
    receipt.write_text(json.dumps(data, indent=2) + '\n')
    return receipt
