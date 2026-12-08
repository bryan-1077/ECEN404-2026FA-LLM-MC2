# GDSII_Validation_Agent.py
"""Validate backend STA/DRC evidence and execute LVS on the final artifacts."""
import argparse
from run_pipeline import AgentReport, utc_now
from innovus_report_parsers import parse_report, ROLES, NUMBER
from pathlib import Path
from physical_evidence import RECEIPT, validate_physical_checks, build_configuration, fingerprint, failure, complete_details

import os
import re
import json
import runpy
import shutil
import subprocess
import tempfile
from collections import Counter
# Optional dependency for GDSII parsing
try:
    import gdspy
    GDSPY_AVAILABLE = True
except ImportError:
    GDSPY_AVAILABLE = False


# ============================================================
# Utility Functions
# ============================================================

def read_file_safely(path):
    if not path or not os.path.isfile(path):
        return None
    try:
        with open(path, "r", errors="ignore") as f:
            return f.read()
    except Exception:
        return None


def file_exists(path):
    return path is not None and os.path.isfile(path)


def find_report_files(report_dir):
    """Automatically find report files in GDSII_Reports folder"""
    reports = {}
    if not os.path.isdir(report_dir):
        return reports

    for fname in sorted(os.listdir(report_dir)):
        path = os.path.join(report_dir, fname)
        if re.search(r'timing', fname, re.IGNORECASE):
            reports['timing'] = path
        elif re.search(r'messages', fname, re.IGNORECASE):
            reports['sim_log'] = path
        elif re.search(r'gates|check_design_post|check_unresolved', fname, re.IGNORECASE):
            reports['compile_log'] = path
        elif re.search(r'coverage', fname, re.IGNORECASE):
            reports['coverage'] = path
    return reports


# ============================================================
# Verilog / Netlist Parsing
# ============================================================

def extract_module_blocks(verilog_text):
    if not verilog_text:
        return []
    pattern = re.compile(
        r'\bmodule\s+([a-zA-Z_$][\w$]*|\\[^\s]+)\s*(.*?)(?=\bendmodule\b)',
        re.MULTILINE | re.DOTALL
    )
    verilog_text = re.sub(r'//[^\n]*|/\*.*?\*/', '', verilog_text, flags=re.DOTALL)
    modules = []
    for match in pattern.finditer(verilog_text):
        module_name = match.group(1)
        block_text = match.group(0)
        modules.append((module_name, block_text))
    return modules


def extract_module_names(verilog_text):
    return [name for name, _ in extract_module_blocks(verilog_text)]


def extract_ports_from_module_block(module_block_text):
    if not module_block_text:
        return []
    clean = re.sub(r'//[^\n]*|/\*.*?\*/', '', module_block_text, flags=re.DOTALL)
    header = re.match(r'\s*module\s+(?:[a-zA-Z_$][\w$]*|\\[^\s]+)\s*', clean)
    if not header:
        return []
    tail = clean[header.end():].lstrip()
    def take_group(text):
        if not text.startswith('('):
            return '', text
        depth = 0
        for i, char in enumerate(text):
            if char == '(':
                depth += 1
            elif char == ')':
                depth -= 1
                if depth == 0:
                    return text[1:i], text[i+1:].lstrip()
        return '', ''
    if tail.startswith('#'):
        _, tail = take_group(tail[1:].lstrip())
    port_blob, _ = take_group(tail)
    raw_ports = [p.strip() for p in port_blob.split(",")]
    ports = []
    for item in raw_ports:
        item = re.sub(r'\b(input|output|inout|wire|reg|logic|signed|unsigned)\b', '', item)
        item = re.sub(r'\[[^\]]+\]', '', item)
        item = item.strip()
        if not item:
            continue
        tokens = item.split()
        port_name = tokens[-1]
        ports.append(port_name)
    return list(dict.fromkeys(ports))


def detect_top_module(module_names, verilog_text):
    if not module_names or not verilog_text:
        return module_names[0] if module_names else None
    instantiated = set()
    for mod_name, block_text in extract_module_blocks(verilog_text):
        for candidate in module_names:
            if candidate == mod_name:
                continue
            inst_pat = r'(?<![\w$])' + re.escape(candidate) + r'\s+(?:#\s*\(.*?\)\s*)?(?:[a-zA-Z_$][\w$]*|\\[^\s]+)\s*\(' 
            if re.search(inst_pat, block_text, re.DOTALL):
                instantiated.add(candidate)
    top_candidates = [m for m in module_names if m not in instantiated]
    return top_candidates[0] if len(top_candidates) == 1 else None


def find_clock_and_reset_ports(port_names):
    clocks = []
    resets = []
    for p in port_names:
        lp = p.lower()
        if "clk" in lp or "clock" in lp:
            clocks.append(p)
        if "rst" in lp or "reset" in lp:
            resets.append(p)
    return list(dict.fromkeys(clocks)), list(dict.fromkeys(resets))


# ============================================================
# Agent 1: Structure / Netlist Consistency
# ============================================================

class StructureNetlistConsistencyAgent:
    def __init__(self, netlist_file, required_modules=None, required_ports=None, top_module=None):
        self.top_module = top_module
        self.netlist_file = netlist_file
        self.required_modules = required_modules or []
        self.required_ports = required_ports or []
        self.report = {}

    def run(self):
        text = read_file_safely(self.netlist_file)
        if not text:
            self.report = {"pass": False, "reason": "Netlist not found"}
            return self.report
        module_names = extract_module_names(text)
        top_module = self.top_module or detect_top_module(module_names, text)
        ports = []
        clocks, resets = [], []
        for mod_name, block_text in extract_module_blocks(text):
            if mod_name == top_module:
                ports = extract_ports_from_module_block(block_text)
                clocks, resets = find_clock_and_reset_ports(ports)
                break
        missing_modules = [m for m in self.required_modules if m not in module_names]
        missing_ports = [p for p in self.required_ports if p not in ports]
        self.report = {
            "top_module": top_module,
            "modules_found": module_names,
            "ports_found": ports,
            "reason": ("Top module missing or ambiguous; supply --top" if top_module not in module_names
                       else "Duplicate module declarations" if len(module_names) != len(set(module_names))
                       else "Required modules or ports missing" if missing_modules or missing_ports else ""),
            "missing_required_modules": missing_modules,
            "missing_required_ports": missing_ports,
            "clocks_found": clocks,
            "resets_found": resets,
            "pass": len(missing_modules) == 0 and len(missing_ports) == 0 and top_module in module_names and len(module_names) == len(set(module_names))
        }
        return self.report


# ============================================================
# Agent 2: GDSII Layout Structure Consistency
# ============================================================

class GDSIILayoutStructureConsistencyAgent:
    def __init__(self, gds_file, expected_modules=None, top_cell=None, gds_libraries=None):
        self.gds_libraries = gds_libraries or []
        self.top_cell = top_cell
        self.gds_file = gds_file
        self.expected_modules = expected_modules or []
        self.report = {}

    def parse_gds(self):
        if not GDSPY_AVAILABLE:
            return {"available": False, "reason": "gdspy not installed"}
        if not file_exists(self.gds_file):
            return {"available": False, "reason": "GDS file not found"}
        try:
            lib = gdspy.GdsLibrary()
            lib.read_gds(self.gds_file)
            for path in self.gds_libraries:
                lib.read_gds(path)
            for cell in lib.cells.values():
                for ref in cell.references:
                    if isinstance(ref.ref_cell, str) and ref.ref_cell in lib.cells:
                        ref.ref_cell = lib.cells[ref.ref_cell]
            all_cells = list(lib.cells.keys())
            top_candidates = [cell.name for cell in lib.top_level()]
            references = {cell_name: [getattr(ref.ref_cell, "name", ref.ref_cell) for ref in getattr(cell, "references", [])] for cell_name, cell in lib.cells.items()}
            return {"available": True, "cells": all_cells, "top_candidates": top_candidates, "references": references}
        except Exception as e:
            return {"available": False, "reason": str(e)}

    def run(self):
        parsed = self.parse_gds()
        if not parsed["available"]:
            self.report = {"pass": False, "reason": parsed.get("reason")}
            return self.report
        gds_cells = parsed["cells"]
        gds_top = self.top_cell or (parsed["top_candidates"][0] if len(parsed["top_candidates"]) == 1 else None)
        unresolved = sorted({ref for refs in parsed["references"].values() for ref in refs if ref not in gds_cells})
        missing_in_gds = [m for m in self.expected_modules if m not in gds_cells]
        extra_in_gds = [c for c in gds_cells if c not in self.expected_modules]
        instance_counts = {}
        if gds_top and gds_top in parsed["references"]:
            instance_counts = dict(Counter(parsed["references"][gds_top]))
        self.report = {
            "gds_available": True,
            "reason": ("Layout top missing or ambiguous; supply --gds-top if renamed" if gds_top not in parsed["top_candidates"]
                       else "Unresolved layout references" if unresolved else "Required cells missing" if missing_in_gds else ""),
            "gds_top": gds_top,
            "top_candidates": parsed["top_candidates"],
            "unresolved_references": unresolved,
            "cells_found": gds_cells,
            "missing_expected_cells": missing_in_gds,
            "extra_cells": extra_in_gds,
            "top_cell_instance_counts": instance_counts,
            "pass": len(missing_in_gds) == 0 and gds_top in parsed["top_candidates"] and not unresolved
        }
        return self.report


# ============================================================
# Agent 3: Protocol / Assertion Compliance
# ============================================================

class ProtocolAssertionComplianceAgent:
    def __init__(self, sim_log_file=None):
        self.sim_log_file = sim_log_file
        self.report = {}

    def run(self):
        text = read_file_safely(self.sim_log_file)
        if not text:
            self.report = {"pass": False, "reason": "Simulation log missing"}
            return self.report
        fail_patterns = ["ASSERTION.*FAIL","Assertion.*failed","protocol violation","JEDEC.*violation"]
        fails = [line.strip() for line in text.splitlines() if any(re.search(p, line, re.IGNORECASE) for p in fail_patterns)]
        passes = [line.strip() for line in text.splitlines() if re.search(r'ASSERTION.*PASS|Assertion.*passed', line, re.IGNORECASE)]
        self.report = {"assertions_passed_count": len(passes), "assertions_failed_count": len(fails), "pass": len(fails)==0 and len(passes)>0}
        return self.report


# ============================================================
# Agent 4: Gate-Level / Synthesized Netlist Validation
# ============================================================

class GateLevelSynthesizedNetlistValidationAgent:
    def __init__(self, netlist_file, compile_log_file=None, sim_log_file=None):
        self.netlist_file = netlist_file
        self.compile_log_file = compile_log_file
        self.sim_log_file = sim_log_file
        self.report = {}

    def run(self):
        netlist_exists = file_exists(self.netlist_file)
        compile_text = read_file_safely(self.compile_log_file)
        sim_text = read_file_safely(self.sim_log_file)
        compile_errors = [l for l in (compile_text or "").splitlines() if "error" in l.lower()]
        compile_warnings = [l for l in (compile_text or "").splitlines() if "warning" in l.lower()]
        sim_errors = [l for l in (sim_text or "").splitlines() if "error" in l.lower()]
        sim_warnings = [l for l in (sim_text or "").splitlines() if "warning" in l.lower()]
        compile_pass = bool(compile_text) and len(compile_errors)==0
        sim_pass = bool(sim_text) and len(sim_errors)==0
        self.report = {"netlist_file_found": netlist_exists, "compile_pass": compile_pass, "simulation_pass": sim_pass,
                       "compile_warnings": len(compile_warnings), "compile_errors": len(compile_errors),
                       "sim_warnings": len(sim_warnings), "sim_errors": len(sim_errors),
                       "pass": netlist_exists and compile_pass and sim_pass}
        return self.report


# ============================================================
# Agent 5: Timing Constraint Sanity
# ============================================================

class TimingConstraintSanityAgent:
    def __init__(self, timing_report_file=None):
        self.timing_report_file = timing_report_file
        self.report = {}

    def run(self):
        text = read_file_safely(self.timing_report_file)
        if not text:
            self.report = {"pass": False, "reason": "Timing report missing"}
            return self.report
        clocks = [l for l in text.splitlines() if "clock" in l.lower()]
        unconstrained_paths = sum(1 for l in text.splitlines() if "unconstrained" in l.lower())
        self.report = {"clock_reference_count": len(clocks), "unconstrained_paths": unconstrained_paths,
                       "pass": len(clocks)>0 and unconstrained_paths==0}
        return self.report


# ============================================================
# Agent 6: Coverage / Test Completeness
# ============================================================

class CoverageTestCompletenessAgent:
    def __init__(self, coverage_report_file=None):
        self.coverage_report_file = coverage_report_file
        self.report = {}

    def run(self):
        text = read_file_safely(self.coverage_report_file)
        self.report = {"functional_coverage": None, "code_coverage": None, "pass": False, "reason": "Coverage report parsing is not implemented"}
        return self.report


# ============================================================
# Validation 2 Orchestrator
# ============================================================

def inspect_backend_report(path, expected_top=None):
    """Import report evidence using production adapters and existing naming conventions.

    A conventional antenna report name supplies the role missing from Innovus's
    otherwise ambiguous clean report. Content still has to establish the result.
    No experiment code or fixture-required category policy is used here.
    """
    name = os.path.basename(path).lower()
    role = 'antenna' if re.search(r'(?:^|[._-])antenna(?:[._-]|$)', name) else None
    parsed = parse_report(path, expected_top=expected_top, role=role)
    checks = parsed['checks']
    gating = [row for row in checks if row['gating']]
    if parsed['status'] in ('ERROR', 'FAIL'):
        status = parsed['status']
    elif parsed['status'] == 'INCOMPLETE':
        status = 'NOT_TESTED'
    elif gating and any(row['status'] == 'PASS' for row in gating):
        status = 'PASS'
    else:
        status = 'NOT_TESTED'
    # Keep the original report envelope and flat finding fields for consumers;
    # richer check records retain path details, metrics and diagnostic scope.
    findings, seen = [], set()
    for row in checks:
        for item in row['evidence']:
            line = item['text']
            values = []
            count = re.match(r'^\s*(Unresolved References|Undriven .*?|Multidriven .*?)\s+(\d+)\s*$', line, re.I)
            violations = re.match(r'^\s*(?:Total\s+)?(DRC violations|DRC errors|Unconstrained paths)\s*[:=]\s*(\d+)\s*$', line, re.I)
            slack = re.search(r'\bslack\s*(?:\((?:MET|VIOLATED)\))?\s*[:=]*\s*(' + NUMBER + r')\b', line, re.I)
            path_check = re.match(r'^\s*Path\s+\d+:\s*(MET|VIOLATED)\b', line, re.I)
            lvs = re.match(r'^\s*LVS\s*[:=]\s*(PASS|FAIL)\s*$', line, re.I)
            severity = re.match(r'^\s*\|[^|]+\|\s*(Error|Fatal)\s*\|\s*(\d+)\|', line, re.I)
            for match in (count, violations):
                if match:
                    values.append((match[1].strip(), int(match[2]), 'FAIL' if int(match[2]) else 'PASS'))
            if slack:
                values.append(('reported_slack_in_report_units', float(slack[1]),
                               'FAIL' if float(slack[1]) < 0 else 'PASS'))
            if path_check:
                values.append(('reported_timing_path', path_check[1].upper(),
                               'FAIL' if path_check[1].upper() == 'VIOLATED' else 'PASS'))
            if lvs:
                values.append(('backend_reported_LVS_status', lvs[1].upper(), lvs[1].upper()))
            if severity:
                values.append(('backend_' + severity[1].lower() + '_count', int(severity[2]),
                               'FAIL' if int(severity[2]) else 'PASS'))
            elif re.match(r'^\s*(?:ERROR|FATAL)(?:\s*[:\[]|\s+-)', line):
                values.append(('backend_error', line.strip(), 'FAIL'))
            if not values:
                values.append((row['category'], row['metrics'], row['status']))
            for kind, value, status_value in values:
                key = (item['line'], kind)
                if key not in seen:
                    seen.add(key)
                    findings.append({'line': item['line'], 'check': kind, 'value': value,
                                     'status': status_value, 'evidence': line.strip(),
                                     'gating': row['gating']})
    return dict(parsed, status=status, parser_status=parsed['status'],
                findings=findings, reason=parsed['reason'] or
                ('Recognized imported checks; see category results and coverage limitations.'
                 if status == 'PASS' else
                 'Evidence failed or is incomplete; see imported checks.'),
                role_basis='existing antenna report filename convention' if role else None)


def summarize_backend_evidence(reports):
    """Expose absent/partial categories without introducing new required evidence."""
    summary = {}
    for category in ROLES:
        rows = [check for report in reports for check in report['checks']
                if check['category'] == category and check['gating']]
        statuses = [row['status'] for row in rows]
        status = ('FAIL' if 'FAIL' in statuses else
                  'INCOMPLETE' if any(s != 'PASS' for s in statuses) else
                  'PASS' if rows else 'MISSING')
        summary[category] = {'status': status, 'required': False, 'checks': rows}
    return summary


class LVSInputPreparation:
    """Conservative SKY130 adapter for named-port structural Verilog and DEF 5.x.

    Original inputs are immutable. Unsupported syntax/geometry fails closed;
    supplying a model or a label never establishes electrical equivalence.
    """
    identifier = re.compile(r'[A-Za-z_$][\w$]*\Z')
    token = re.compile(r'\s+|//[^\n]*|/\*.*?\*/|\\[^\s]+|[A-Za-z_$][\w$]*|\d+[\w\']*|.', re.S)

    def __init__(self, build, config, prerequisites, work):
        self.build, self.config = Path(build).resolve(), config
        self.settings, self.work = prerequisites, Path(work)
        self.inputs, self.models, self.lef_pins = [], {}, {}
        self.primitive_types = {}

    def read(self, path):
        record = fingerprint(path)
        text = Path(record['path']).read_bytes().decode('utf-8')
        if fingerprint(path) != record:
            raise ValueError('LVS input changed while reading: ' + str(path))
        self.inputs.append(record)
        return text

    def discover(self):
        summary = self.read(self.build / 'setup_summary.txt')
        def field(name):
            values = re.findall(r'^' + re.escape(name) + r'\s*:\s*(.+)$', summary, re.M)
            if len(values) != 1:
                raise ValueError('Missing or ambiguous LVS configuration field: ' + name)
            return values[0].strip()
        self.pdk = Path(field('PDK root')).resolve()
        if self.pdk.name not in ('sky130A', 'sky130B'):
            raise ValueError('Unsupported LVS preparation technology: ' + str(self.pdk))
        lefs = [Path(p.strip()).resolve() for p in field('LEFs').split(',')]
        libraries = set()
        for path in lefs:
            try:
                parts = path.relative_to(self.pdk / 'libs.ref').parts
            except ValueError:
                raise ValueError('LVS LEF is outside configured PDK: ' + str(path))
            if len(parts) != 3 or parts[1] not in ('lef', 'techlef'):
                raise ValueError('Unsupported LVS library path: ' + str(path))
            libraries.add(parts[0])
            text = self.read(path)
            for cell, body in re.findall(r'\bMACRO\s+(\S+)(.*?)\bEND\s+\1\b', text, re.S):
                if cell in self.lef_pins:
                    raise ValueError('Duplicate LVS LEF cell: ' + cell)
                pins = {}
                for pin, description in re.findall(r'\bPIN\s+(\S+)(.*?)\bEND\s+\1\b', body, re.S):
                    uses = re.findall(r'\bUSE\s+(\w+)\s*;', description)
                    if pin in pins or len(uses) != 1:
                        raise ValueError('Ambiguous LVS LEF pin: ' + cell + '/' + pin)
                    pins[pin] = uses[0]
                self.lef_pins[cell] = pins
        expected = sorted(str(self.pdk / 'libs.ref' / lib / 'spice' / (lib + '.spice')) for lib in libraries)
        configured = self.settings.get('models')
        if configured and sorted(str(Path(p).resolve()) for p in configured) != expected:
            raise ValueError('Configured LVS models disagree with build LEF libraries')
        self.settings['models'] = expected
        for key, relative in [('magicrc', 'magic/' + self.pdk.name + '.magicrc'),
                              ('deck', 'netgen/' + self.pdk.name + '_setup.tcl')]:
            path = self.pdk / 'libs.tech' / relative
            if self.settings.get(key) and Path(self.settings[key]).resolve() != path.resolve():
                raise ValueError('Configured LVS {} disagrees with build PDK'.format(key))
            self.settings[key] = str(path)
            self.read(path)
        self.tech = self.pdk / 'libs.tech/magic' / (self.pdk.name + '.tech')
        tech = self.read(self.tech)
        # Only four-terminal MOS primitives declared by this technology are
        # supported. Declaring their native device type avoids empty-subcircuit
        # placeholders; it retains D/G/S/B connectivity and device properties.
        for name, gate in re.findall(r'^\s*device\s+msubcircuit\s+(\S+)\s+(\S+)', tech, re.M):
            if re.fullmatch(r'sky130_\w*__(?:special_)?nfet[\w]*', name) and 'nfet' in gate:
                self.primitive_types[name] = 'nmos'
            elif re.fullmatch(r'sky130_\w*__(?:special_)?pfet[\w]*', name) and 'pfet' in gate:
                self.primitive_types[name] = 'pmos'
        self.magic_layers = {}
        for internal, names in re.findall(r'^\s*routing\s+(\S+)\s+([^\n]+)', tech, re.M):
            for name in names.split():
                self.magic_layers[name] = internal
        for path in expected:
            text = self.read(path)
            # Includes and parameterized library circuits need an explicit adapter.
            if re.search(r'^\s*\.(?:include|lib|param)\b', text, re.I | re.M):
                raise ValueError('Unsupported standard-cell SPICE directives: ' + path)
            joined = re.sub(r'\n\s*\+\s*', ' ', text)
            for name, pins, body in re.findall(r'^\s*\.subckt\s+(\S+)\s*([^\n]*)\n(.*?)^\s*\.ends[^\n]*', joined, re.I | re.M | re.S):
                ports = pins.split()
                if name in self.models or len(ports) != len(set(ports)) or any('=' in p for p in ports):
                    raise ValueError('Duplicate or unsupported standard-cell definition: ' + name)
                self.models[name] = (ports, body)
        if not self.models or not self.primitive_types:
            raise ValueError('Unsupported standard-cell definitions or Magic MOS device declarations')
        self.layer_map = {}
        maptext = self.read(self.build / 'streamOut.map')
        for line in maptext.splitlines():
            words = line.split('#', 1)[0].split()
            if len(words) != 4 or words[0] == 'NAME':
                continue
            layer, purposes, number, datatype = words
            if layer not in self.magic_layers:
                continue
            if not number.isdigit() or not datatype.isdigit():
                continue
            purpose = set(purposes.split(','))
            kind = 'drawing' if purpose & {'NET', 'SPNET'} else 'pin' if purpose & {'PIN', 'LEFPIN'} else None
            if kind:
                values = self.layer_map.setdefault(layer, {})
                pair = (int(number), int(datatype))
                if kind in values and values[kind] != pair:
                    raise ValueError('Ambiguous GDS layer mapping: ' + layer)
                values[kind] = pair
        if not self.layer_map:
            raise ValueError('Missing GDS physical layer mapping')

    def verify_exports(self, gds, reference):
        """Bind the selected artifacts to this build's declared final exports."""
        script = self.read(self.build / 'tcl/run_innovus.tcl')
        outdir = re.findall(r'^set OUTDIR\s+\{([^}]+)\}', script, re.M)
        results = re.findall(r'^set RESULTS_DIR\s+(\{[^{}\n]+\}|[^\s\n]+)\s*$', script, re.M)
        if len(outdir) != 1 or len(results) != 1:
            raise ValueError('Missing or ambiguous LVS build output-directory configuration')
        variables = {'TOP': self.config['top'], 'OUTDIR': str(self.build)}
        def expand(raw):
            raw = re.sub(r'\$(?:\{(TOP|OUTDIR|RESULTS_DIR)\}|(TOP|OUTDIR|RESULTS_DIR)(?![\w:]))',
                         lambda m: variables.get(m[1] or m[2], m[0]), raw)
            path = Path(raw)
            if '$' in raw or not path.is_absolute():
                raise ValueError('Unsupported LVS export path expression: ' + raw)
            try:
                return self.build / path.relative_to(outdir[0])
            except ValueError:
                return path
        variables['RESULTS_DIR'] = str(expand(results[0].strip('{}')))
        for command, selected in [('saveNetlist', reference), ('streamOut', gds)]:
            exports = re.findall(r'(?:^|[;{])\s*' + command +
                                 r'\s+(?:\{([^{}\n]+)\}|((?:\$\{[A-Za-z_]\w*\}|[^\s{}])+))',
                                 script, re.M)
            if not exports:
                raise ValueError('Missing declared final LVS artifact export: ' + command)
            raw = next(value for value in exports[-1] if value)
            if expand(raw).resolve() != Path(selected).resolve():
                raise ValueError('Selected LVS input does not match declared final {} export: {}'.format(command, selected))

    @classmethod
    def tokens(cls, source):
        return [(m[0], m.start(), m.end()) for m in cls.token.finditer(source)
                if not m[0].isspace() and not m[0].startswith(('//', '/*'))]

    @staticmethod
    def split(tokens, separator=','):
        result, start, depth = [], 0, 0
        for i, t in enumerate(tokens):
            if t[0] in ('(', '[', '{'):
                depth += 1
            elif t[0] in (')', ']', '}'):
                depth -= 1
            if depth < 0:
                raise ValueError('Unbalanced structural Verilog expression')
            if t[0] == separator and depth == 0:
                result.append(tokens[start:i]); start = i + 1
        if depth:
            raise ValueError('Unbalanced structural Verilog expression')
        result.append(tokens[start:])
        return result

    @classmethod
    def verilog(cls, source):
        """Parse a deliberately bounded structural subset, retaining source spans."""
        tokens = cls.tokens(source); modules = {}; i = 0
        while i < len(tokens):
            if tokens[i][0] != 'module' or i + 3 >= len(tokens):
                raise ValueError('Unsupported Verilog outside structural module')
            name = tokens[i + 1][0]
            if not cls.identifier.fullmatch(name) or name in modules or tokens[i + 2][0] != '(':
                raise ValueError('Duplicate/unsupported module declaration: ' + name)
            start = i + 3; end = start
            while end < len(tokens) and tokens[end][0] != ';':
                end += 1
            if end == len(tokens) or tokens[end - 1][0] != ')':
                raise ValueError('Unsupported module header: ' + name)
            header = tokens[start:end - 1]; ports = []; declared = {}; bus = None; direction = None
            ansi = any(t[0] in ('input', 'output', 'inout') for t in header)
            def declaration(parts, inherited=None):
                bus, direction = None, inherited
                values = []
                for part in cls.split(parts):
                    part = list(part)
                    if not part:
                        continue
                    if part[0][0] in ('input', 'output', 'inout', 'wire', 'supply0', 'supply1'):
                        direction = part.pop(0)[0]; bus = None
                    if part and part[0][0] == 'wire':
                        part.pop(0)
                    if part and part[0][0] == '[':
                        if len(part) < 6 or [p[0] for p in part[:5]][::2] != ['[', ':', ']']:
                            raise ValueError('Unsupported Verilog vector declaration')
                        try:
                            hi, lo = int(part[1][0]), int(part[3][0])
                        except ValueError:
                            raise ValueError('Nonconstant LVS vector bounds')
                        bus = (hi, lo); part = part[5:]
                    if len(part) != 1 or not (cls.identifier.fullmatch(part[0][0]) or part[0][0].startswith('\\')):
                        raise ValueError('Unsupported Verilog declaration')
                    ident = part[0][0].lstrip('\\'); values.append(ident)
                    if direction:
                        if ident in declared:
                            old = declared[ident]
                            if old[0] != 'wire' and direction != 'wire':
                                raise ValueError('Duplicate Verilog declaration: ' + ident)
                        if direction != 'wire' or ident not in declared:
                            declared[ident] = (direction, bus)
                return values
            ports = declaration(header) if ansi else [p[0][0].lstrip('\\') for p in cls.split(header) if p]
            if not ansi and any(len(p) != 1 for p in cls.split(header) if p):
                raise ValueError('Unsupported non-ANSI interface')
            if len(ports) != len(set(ports)):
                raise ValueError('Duplicate Verilog interface port')
            instances, assignments, instance_names = [], [], set(); i = end + 1
            while i < len(tokens) and tokens[i][0] != 'endmodule':
                stop = i
                while stop < len(tokens) and tokens[stop][0] not in (';', 'endmodule'):
                    stop += 1
                if stop == len(tokens) or tokens[stop][0] != ';':
                    raise ValueError('Unterminated structural Verilog statement')
                row = tokens[i:stop]; kind = row[0][0]
                if kind in ('input', 'output', 'inout', 'wire', 'supply0', 'supply1'):
                    declaration(row)
                elif kind == 'assign':
                    assignments.append(row[1:])
                else:
                    if (len(row) < 4 or not cls.identifier.fullmatch(kind) or
                            not (cls.identifier.fullmatch(row[1][0]) or row[1][0].startswith('\\')) or
                            row[2][0] != '(' or row[-1][0] != ')'):
                        raise ValueError('Unsupported structural Verilog statement: ' + kind)
                    connections = {}
                    for group in cls.split(row[3:-1]):
                        if not group or len(group) < 4 or group[0][0] != '.' or group[2][0] != '(' or group[-1][0] != ')':
                            raise ValueError('LVS requires named instance connections')
                        pin = group[1][0].lstrip('\\')
                        if pin in connections:
                            raise ValueError('Duplicate instance pin: ' + pin)
                        connections[pin] = group[3:-1]
                    if row[1][0] in instance_names:
                        raise ValueError('Duplicate Verilog instance')
                    instance_names.add(row[1][0])
                    instances.append({'type': kind, 'name': row[1][0], 'connections': connections,
                                      'insert': row[-1][1]})
                i = stop + 1
            if i == len(tokens):
                raise ValueError('Missing endmodule: ' + name)
            for port in ports:
                if port not in declared or declared[port][0] not in ('input', 'output', 'inout'):
                    raise ValueError('Missing interface declaration: ' + port)
            modules[name] = {'ports': ports, 'declared': declared, 'instances': instances, 'assignments': assignments,
                             'header_insert': tokens[end - 1][1], 'declaration_insert': tokens[end][2], 'ansi': ansi}
            i += 1
        return modules

    def validate_cell(self, name, visiting=None):
        visiting = set() if visiting is None else visiting
        if name in visiting or name not in self.models or name not in self.lef_pins:
            raise ValueError('Missing, recursive or unsupported standard-cell definition: ' + name)
        pins, body = self.models[name]
        roles = self.lef_pins[name]
        if set(pins) != set(roles):
            raise ValueError('SPICE/LEF pin disagreement for cell: ' + name)
        pg = {p: roles[p] for p in pins if roles[p] in ('POWER', 'GROUND')}
        if not pg or any(p not in self.config['pg_mapping'] for p in pg):
            raise ValueError('Missing configured PG mapping for cell: ' + name)
        for line in body.splitlines():
            row = line.strip().split()
            if not row or row[0].startswith('*'):
                continue
            if (row[0][0].upper() not in ('X', 'M') or len(row) < 6 or row[5] not in self.primitive_types or
                    any('=' not in token for token in row[6:])):
                raise ValueError('Unsupported standard-cell device definition: ' + name)
        if not any(line.strip() and not line.strip().startswith('*') for line in body.splitlines()):
            if set(pins) != set(pg):
                raise ValueError('Empty functional standard-cell definition: ' + name)
        return pg

    def prepare_reference(self, reference, top):
        source = self.read(reference); modules = self.verilog(source)
        if top not in modules or set(modules) & set(self.models):
            raise ValueError('Missing top or library/module name collision')
        mapping = self.config['pg_mapping']
        if not mapping or any(not self.identifier.fullmatch(v) for v in mapping.values()):
            raise ValueError('Missing or unsupported supply-net mapping')
        required, visited, edits, roles = {}, set(), [], {}
        def visit(name, stack):
            if name in stack:
                raise ValueError('Recursive reference hierarchy: ' + name)
            if name in required:
                return required[name]
            module = modules[name]; supplies = set(); stack = stack | {name}; visited.add(name)
            for instance in module['instances']:
                cell = instance['type']
                if cell in modules:
                    nets = visit(cell, stack); pg = {net: net for net in nets}
                    allowed = set(modules[cell]['ports']) | nets
                else:
                    pins = self.validate_cell(cell); pg = {p: mapping[p] for p in pins}; allowed = set(self.models[cell][0])
                    for pin, role in pins.items():
                        net = mapping[pin]
                        if net in roles and roles[net] != role:
                            raise ValueError('Supply net mapped as both power and ground: ' + net)
                        roles[net] = role
                unknown = set(instance['connections']) - allowed
                if unknown:
                    raise ValueError('Unknown reference pins on {}: {}'.format(cell, sorted(unknown)))
                additions = []
                for pin, net in sorted(pg.items()):
                    supplies.add(net)
                    existing = instance['connections'].get(pin)
                    if existing is not None:
                        if [t[0] for t in existing] != [net]:
                            raise ValueError('Reference power/ground mapping mismatch {} -> {} on {}'.format(pin, net, instance['name']))
                    else:
                        additions.append('.{}({})'.format(pin, net))
                if additions:
                    prefix = ', ' if instance['connections'] else ''
                    edits.append((instance['insert'], prefix + ', '.join(additions)))
            for net in supplies:
                if net in module['declared']:
                    kind, bus = module['declared'][net]
                    if bus or kind not in ('wire', 'input', 'inout'):
                        raise ValueError('Conflicting supply declaration: ' + net)
                for assignment in module['assignments']:
                    lhs = [t[0] for t in assignment[:next((i for i, t in enumerate(assignment) if t[0] == '='), len(assignment))]]
                    if net in lhs:
                        raise ValueError('Reference drives configured supply: ' + net)
            missing = sorted(supplies - set(module['ports']))
            if missing:
                suffix = ', ' if module['ports'] else ''
                additions = ', '.join(('inout ' if module['ansi'] else '') + net for net in missing)
                edits.append((module['header_insert'], suffix + additions))
                if not module['ansi']:
                    edits.append((module['declaration_insert'], '\n inout ' + ', '.join(missing) + ';\n'))
            required[name] = supplies
            return supplies
        visit(top, set())
        if visited != set(modules):
            raise ValueError('Unassociated reference modules: ' + ', '.join(sorted(set(modules) - visited)))
        prepared = source
        # Insertion-only edits preserve every original byte. Verify reversibility
        # and reparse to check that every original functional expression survives.
        # Reconstruct once in source order to avoid quadratic full-file copies.
        chunks, cursor, output_edits, length = [], 0, [], 0
        for position, addition in sorted(edits):
            chunks.extend([source[cursor:position], addition]); length += position - cursor
            output_edits.append({'offset': length, 'text': addition}); length += len(addition); cursor = position
        chunks.append(source[cursor:]); prepared = ''.join(chunks)
        original_chunks, cursor = [], 0
        for edit in output_edits:
            a, text = edit['offset'], edit['text']
            if prepared[a:a + len(text)] != text:
                raise ValueError('LVS reference edit audit differs from generated bytes')
            original_chunks.append(prepared[cursor:a]); cursor = a + len(text)
        original_chunks.append(prepared[cursor:])
        if ''.join(original_chunks) != source:
            raise ValueError('LVS reference transformation is not reversible')
        checked = self.verilog(prepared)
        for name, module in modules.items():
            before, after = module['instances'], checked[name]['instances']
            if len(before) != len(after):
                raise ValueError('LVS preparation changed instance count')
            for old, new in zip(before, after):
                if (old['name'], old['type']) != (new['name'], new['type']):
                    raise ValueError('LVS preparation changed instance association')
                for pin, expression in old['connections'].items():
                    if [t[0] for t in expression] != [t[0] for t in new['connections'][pin]]:
                        raise ValueError('LVS preparation changed original connectivity')
        ports = []
        for port in checked[top]['ports']:
            bus = checked[top]['declared'][port][1]
            if bus:
                hi, lo = bus
                if abs(hi - lo) > 100000:
                    raise ValueError('Unsupported LVS vector size')
                ports.extend('{}[{}]'.format(port, i) for i in range(min(hi, lo), max(hi, lo) + 1))
            else:
                ports.append(port)
        path = self.work / 'reference_lvs.v'; path.write_text(prepared)
        audit = {'original': fingerprint(reference), 'prepared': fingerprint(path), 'top': top,
                 'pg_mapping': mapping, 'supply_roles': roles, 'ports': ports,
                 'edits': output_edits, 'reversible': True, 'original_connections_preserved': True}
        (self.work / 'reference_preparation.json').write_text(json.dumps(audit, indent=2) + '\n')
        return path, ports, roles

    @staticmethod
    def orient(x, y, orientation):
        transforms = {'N': (x, y), 'S': (-x, -y), 'E': (y, -x), 'W': (-y, x),
                      'FN': (-x, y), 'FS': (x, -y), 'FE': (y, x), 'FW': (-y, -x)}
        if orientation not in transforms:
            raise ValueError('Unsupported DEF orientation: ' + orientation)
        return transforms[orientation]

    def prepare_ports(self, gds, top, ports, supplies):
        if not GDSPY_AVAILABLE:
            raise ValueError('GDS geometry verification requires the existing optional gdspy dependency')
        lib = gdspy.GdsLibrary(infile=str(gds))
        if top not in lib.cells or [c.name for c in lib.top_level()] != [top]:
            raise ValueError('Ambiguous GDS top for LVS port preparation')
        self.flatten_cell = top + '_agent5_flat'
        while self.flatten_cell in lib.cells or self.flatten_cell == top + '_extracted':
            self.flatten_cell += '_'
        if top + '_extracted' in lib.cells:
            raise ValueError('GDS cell collides with the derived LVS extraction top')
        cell = lib.cells[top]; unit = lib.unit / 1e-6; grid = lib.precision / 1e-6
        if grid <= 0 or unit <= 0:
            raise ValueError('Invalid GDS coordinate units')
        # Top-level pin geometry is required. Never substitute reference-cell
        # bounding boxes for conductor polygons.
        polygons = {}
        for polyset in cell.polygons:
            for poly, layer, datatype in zip(polyset.polygons, polyset.layers, polyset.datatypes):
                polygons.setdefault((layer, datatype), []).append(poly * unit)
        for path in cell.paths:
            for spec, values in path.get_polygons(by_spec=True).items():
                polygons.setdefault(spec, []).extend(p * unit for p in values)
        labels = cell.get_labels(depth=0)
        names = set(ports)
        if len(names) != len(ports):
            raise ValueError('Duplicate reference interface ports')
        by_name = {}
        for label in labels:
            if label.text in names:
                by_name.setdefault(label.text, []).append(label)
        if any(len(v) != 1 for v in by_name.values()):
            raise ValueError('Ambiguous GDS pin labels: duplicate interface label')
        defs = []
        for path in sorted(Path(gds).parent.glob('*.def')):
            designs = re.findall(r'^\s*DESIGN\s+(\S+)\s*;', self.read(path), re.M)
            if designs == [top]:
                defs.append(path)
        if len(defs) > 1:
            raise ValueError('Ambiguous matching DEF')
        deftext, pins, scale = None, {}, None
        if defs:
            deftext = self.read(defs[0])
            designs = re.findall(r'^\s*DESIGN\s+(\S+)\s*;', deftext, re.M)
            units = re.findall(r'\bUNITS\s+DISTANCE\s+MICRONS\s+(\d+)\s*;', deftext)
            if designs != [top] or len(units) != 1 or int(units[0]) <= 0:
                raise ValueError('DEF design association or coordinate units mismatch')
            scale = int(units[0])
            section = re.search(r'\bPINS\s+(\d+)\s*;(.*?)\bEND PINS', deftext, re.S)
            if not section:
                raise ValueError('Missing DEF PINS geometry')
            entries = re.findall(r'(?:^|\n)\s*-\s+(.*?);', section[2], re.S)
            if len(entries) != int(section[1]):
                raise ValueError('Incomplete DEF PINS section')
            for entry in entries:
                name = re.match(r'(\S+)', entry)[1]
                net = re.findall(r'\+\s*NET\s+(\S+)', entry)
                placements = re.findall(r'\+\s*(?:PLACED|FIXED)\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)\s*(\w+)', entry)
                rectangles = re.findall(r'\+\s*LAYER\s+(\S+)\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)', entry)
                name = re.sub(r'\\(.)', r'\1', name)
                if name in pins or len(net) != 1 or re.sub(r'\\(.)', r'\1', net[0]) != name:
                    raise ValueError('Duplicate or conflicting DEF pin/net: ' + name)
                if len(placements) != 1 or len(rectangles) != 1:
                    raise ValueError('Unsupported or missing DEF pin geometry: ' + name)
                x, y, orientation = placements[0]; layer, x1, y1, x2, y2 = rectangles[0]
                corners = [self.orient(int(a), int(b), orientation) for a, b in [(x1, y1), (x2, y2)]]
                rect = [(min(p[0] for p in corners) + int(x)) / scale,
                        (min(p[1] for p in corners) + int(y)) / scale,
                        (max(p[0] for p in corners) + int(x)) / scale,
                        (max(p[1] for p in corners) + int(y)) / scale]
                if rect[0] >= rect[2] or rect[1] >= rect[3]:
                    raise ValueError('Degenerate DEF pin rectangle: ' + name)
                pins[name] = (layer, rect, 'DEF_PINS')
            if set(pins) - names:
                raise ValueError('DEF pins absent from intended reference interface')
        def contains(poly, point):
            # Point-in-polygon uses actual shapes, not bounding-box membership.
            return gdspy.inside([point], [poly], precision=max(grid / 100, 1e-9))[0]
        def drawing(layer):
            if layer not in self.layer_map or 'drawing' not in self.layer_map[layer] or layer not in self.magic_layers:
                raise ValueError('Missing physical/Magic layer mapping: ' + layer)
            return self.layer_map[layer]['drawing']
        def label_location(label):
            matches = [layer for layer, values in self.layer_map.items()
                       if values.get('drawing', (None,))[0] == label.layer]
            if len(matches) != 1:
                raise ValueError('Ambiguous existing GDS label layer')
            point = [float(v) * unit for v in label.position]
            layer = matches[0]
            if not any(contains(poly, point) for poly in polygons.get(drawing(layer), [])):
                raise ValueError('GDS label lacks physical conductor: ' + label.text)
            return layer, [point[0] - grid, point[1] - grid, point[0] + grid, point[1] + grid], 'GDS_LABEL'
        records = []
        for name in ports:
            if name in pins:
                layer, rect, basis = pins[name]
                pin_spec = self.layer_map.get(layer, {}).get('pin')
                if pin_spec is None:
                    raise ValueError('Missing GDS pin layer mapping: ' + layer)
                target = gdspy.Rectangle(rect[:2], rect[2:])
                if not any(abs(gdspy.boolean(target, [poly], 'xor', precision=grid / 10).area()) < grid * grid / 10
                           if gdspy.boolean(target, [poly], 'xor', precision=grid / 10) is not None else True
                           for poly in polygons.get(pin_spec, [])):
                    raise ValueError('DEF pin rectangle does not match GDS pin geometry: ' + name)
            elif name in by_name:
                layer, rect, basis = label_location(by_name[name][0])
            elif name in supplies and deftext:
                section = re.search(r'\bSPECIALNETS\s+\d+\s*;(.*?)\bEND SPECIALNETS', deftext, re.S)
                entries = re.findall(r'(?:^|\n)\s*-\s+(.*?);', section[1], re.S) if section else []
                candidates = [e for e in entries if re.match(r'(\S+)', e)[1] == name]
                if len(candidates) != 1:
                    raise ValueError('Missing/ambiguous physical supply geometry: ' + name)
                segment = re.search(r'\+\s*ROUTED\s+(\S+)\s+(\d+)\s+\+\s*SHAPE\s+\w+\s*'
                                    r'\(\s*(-?\d+)\s+(-?\d+)\s*\)\s*\(\s*(-?\d+|\*)\s+(-?\d+|\*)\s*\)', candidates[0])
                if not segment:
                    raise ValueError('Unsupported DEF supply geometry: ' + name)
                layer, width, x1, y1, x2, y2 = segment.groups()
                x1, y1 = int(x1), int(y1); x2 = x1 if x2 == '*' else int(x2); y2 = y1 if y2 == '*' else int(y2)
                if (x1 == x2) == (y1 == y2) or int(width) <= 0:
                    raise ValueError('Invalid DEF supply segment: ' + name)
                x, y = (x1 + x2) / (2 * scale), (y1 + y2) / (2 * scale)
                half = min(int(width) / (4 * scale), abs(x2 - x1 or y2 - y1) / (4 * scale))
                rect, basis = [x - half, y - half, x + half, y + half], 'DEF_SPECIALNET'
            else:
                raise ValueError('Missing required DEF geometry or verified GDS label: ' + name)
            spec = drawing(layer); center = [(rect[0] + rect[2]) / 2, (rect[1] + rect[3]) / 2]
            conductors = [p for p in polygons.get(spec, []) if contains(p, center)]
            if not conductors:
                raise ValueError('Port location lacks actual GDS conductor: ' + name)
            # The entire label rectangle must lie on one existing conductor.
            target = gdspy.Rectangle(rect[:2], rect[2:])
            if not any(gdspy.boolean(target, [p], 'not', precision=grid / 10) is None for p in conductors):
                raise ValueError('Port rectangle is not contained in its GDS conductor: ' + name)
            existing = by_name.get(name, [])
            if existing:
                label = existing[0]; pos = [float(v) * unit for v in label.position]
                if label.layer != spec[0] or not (rect[0] <= pos[0] <= rect[2] and rect[1] <= pos[1] <= rect[3]):
                    raise ValueError('Conflicting existing GDS interface label: ' + name)
            for label in labels:
                pos = [float(v) * unit for v in label.position]
                if label.text != name and label.layer == spec[0] and rect[0] <= pos[0] <= rect[2] and rect[1] <= pos[1] <= rect[3]:
                    raise ValueError('Conflicting GDS labels at port: ' + name)
            for old in records:
                r = old['rect_um']
                if old['layer'] == layer and min(rect[2], r[2]) > max(rect[0], r[0]) and min(rect[3], r[3]) > max(rect[1], r[1]):
                    raise ValueError('Overlapping physical interface definitions')
            records.append({'name': name, 'layer': layer, 'magic_layer': self.magic_layers[layer],
                            'rect_um': rect, 'basis': basis, 'preserve_label': bool(existing)})
        (self.work / 'port_preparation.json').write_text(json.dumps({'top': top, 'gds': fingerprint(gds),
            'def': fingerprint(defs[0]) if defs else None, 'gds_unit': lib.unit, 'gds_precision': lib.precision,
            'ports': records}, indent=2) + '\n')
        return records

    def run(self, gds, reference, top, ports):
        def word(value):
            value = str(value)
            if any(c in value for c in '{}\\\n\r'):
                raise ValueError('Unsupported Tcl literal in LVS input: ' + value)
            return '{' + value + '}'
        extracted = self.work / 'layout.spice'; report = self.work / 'lvs.rpt'
        lines = ['gds read ' + word(gds), 'load ' + word(top), 'select top cell',
                 'flatten ' + word(self.flatten_cell), 'load ' + word(self.flatten_cell),
                 'cellname rename ' + word(self.flatten_cell) + ' ' + word(top + '_extracted'), 'snap internal']
        for index, port in enumerate(ports, 1):
            lines.append('box values ' + ' '.join('{:.12g}um'.format(v) for v in port['rect_um']))
            if not port['preserve_label']:
                lines.append('label ' + word(port['name']) + ' center ' + word(port['magic_layer']))
            lines.append('port ' + word(port['name']) + ' make ' + str(index))
        lines += ['extract do all', 'extract all', 'ext2spice lvs', 'ext2spice -o ' + word(extracted), 'quit -noprompt']
        extraction = self.work / 'extract.tcl'; extraction.write_text('\n'.join(lines) + '\n')
        environment = dict(os.environ)
        home = self.work / 'tool_home'; home.mkdir()
        environment.update(HOME=str(home), TMPDIR=str(self.work), PDK_ROOT=str(self.pdk.parent))
        def execute(command, log):
            with (self.work / log).open('w') as stream:
                code = subprocess.run(command, cwd=str(self.work), env=environment, stdout=stream,
                                      stderr=subprocess.STDOUT, timeout=1800).returncode
            if code:
                raise ValueError('Native LVS execution failed (exit {}): {}'.format(code, self.work / log))
        execute([self.settings['tools']['magic'], '-dnull', '-noconsole', '-rcfile', self.settings['magicrc'], str(extraction)], 'extraction.log')
        text = extracted.read_text()
        header = re.search(r'^\.subckt\s+' + re.escape(top + '_extracted') + r'([^\n]*(?:\n\+[^\n]*)*)', text, re.M)
        if not header or set(header[1].replace('\n+', ' ').split()) != {p['name'] for p in ports}:
            raise ValueError('Magic extracted interface differs from verified reference ports')
        leaf_models = set()
        for line in text.splitlines():
            if line.startswith(('X', 'M')):
                values = line.split()
                if len(values) < 6 or values[5] not in self.primitive_types:
                    raise ValueError('Unsupported extracted device (no verified four-terminal MOS type): ' + line[:160])
                leaf_models.add(values[5])
        if not leaf_models:
            raise ValueError('Magic extracted no supported devices')
        lines = ['readnet spice ' + word(extracted) + ' 1']
        lines += ['readnet spice ' + word(path) + ' 2' for path in self.settings['models']]
        lines += ['readnet verilog ' + word(reference) + ' 2']
        # Flattening only the schematic expands real library transistors. Every
        # body terminal remains present. No ignore/equate/short commands are used.
        lines.append('flatten [list ' + word(top) + ' 2]')
        for circuit in (1, 2):
            for model in sorted(leaf_models):
                lines.append('model [list ' + word(model) + ' ' + str(circuit) + '] ' + self.primitive_types[model])
        lines += ['lvs {1 ' + top + '_extracted} {2 ' + top + '} ' + word(self.settings['deck']) + ' ' + word(report), 'quit']
        comparison = self.work / 'compare.tcl'; comparison.write_text('\n'.join(lines) + '\n')
        execute([self.settings['tools']['netgen'], '-batch', 'source', str(comparison)], 'comparison.log')
        return {'report': fingerprint(report), 'extracted_netlist': fingerprint(extracted),
                'deck': fingerprint(self.settings['deck']), 'models': [fingerprint(p) for p in self.settings['models']],
                'tool': 'netgen', 'returncode': 0, 'top': top, 'pg_mapping': self.config['pg_mapping'],
                'prepared_reference': fingerprint(reference), 'extraction_log': fingerprint(self.work / 'extraction.log'),
                'comparison_log': fingerprint(self.work / 'comparison.log')}


class GDSIIValidationAgent:
    """One explicit backend artifact pair per call; isolated reports for each run."""
    def __init__(self, netlist_file, gds_file, top_module=None, gds_top=None,
                 required_modules=None, required_ports=None, required_cells=None, gds_libraries=None, reports=None, report_dirs=None):
        self.reports = reports or []
        self.report_dirs = report_dirs or []
        self.gds_libraries = [os.path.abspath(p) for p in gds_libraries or []]
        self.netlist_file = os.path.abspath(netlist_file) if netlist_file else None
        self.gds_file = os.path.abspath(gds_file)
        self.top_module = top_module
        self.gds_top = gds_top
        self.required_modules = required_modules or []
        self.required_ports = required_ports or []
        self.required_cells = required_cells or []

    def collect_backend_reports(self):
        paths = [os.path.abspath(p) for p in self.reports]
        for folder in self.report_dirs:
            folder = os.path.abspath(folder)
            if not os.path.isdir(folder):
                paths.append(folder)  # Emit an explicit input error in the report.
                continue
            for root, dirs, files in os.walk(folder):
                dirs[:] = sorted(d for d in dirs if d not in ('verification_reports', '.git'))
                paths.extend(os.path.join(root, name) for name in sorted(files))
        excluded = {os.path.realpath(p) for p in [self.netlist_file, self.gds_file] + self.gds_libraries if p}
        return list(dict.fromkeys(p for p in paths if os.path.realpath(p) not in excluded))

    def physical_receipt(self):
        candidates = [p for p in self.collect_backend_reports() if os.path.basename(p) == RECEIPT]
        adjacent = Path(self.gds_file).parent.parent / 'reports' / RECEIPT
        if adjacent.is_file():
            candidates.append(str(adjacent))
        candidates = sorted(set(os.path.realpath(p) for p in candidates))
        self.receipt_candidates = candidates
        return candidates[0] if len(candidates) == 1 else None

    @staticmethod
    def status_lines(result):
        return ['{}: {}'.format(k, result['physical_checks'][k]['status']) for k in ('DRC', 'LVS', 'STA')] + [
            'AGENT 5 RESULT: ' + ('PASS' if result['status'] == 'PASS' else 'FAIL')]

    @staticmethod
    def lvs_helpers():
        # Load the existing execution adapter without invoking backend preparation
        # or creating a bytecode file beside the read-only backend source.
        return runpy.run_path(str(Path(__file__).resolve().parents[1] / 'backend/physical_checks.py'))

    def execute_lvs(self, receipt, top, layout_top):
        """Execute a fresh extraction/comparison for every call, including validate()."""
        result = {'status': 'FAIL', 'pass': False, 'required': True,
                  'origin': 'agent5_lvs_execution', 'independently_executed': False,
                  'failure_kind': 'setup_error', 'reason': '', 'started_at': utc_now()}
        work = None
        try:
            parent = getattr(self, '_lvs_output_parent', None)
            if parent is None and os.environ.get('RTL_VERIFICATION_REPORT_RUN'):
                candidate = Path(os.environ['RTL_VERIFICATION_REPORT_RUN']) / 'gdsii_validation'
                parent = str(candidate) if candidate.is_dir() else None
            work = Path(tempfile.mkdtemp(prefix='lvs_', dir=parent))
            result.update(output_directory=str(work), log_path=str(work / 'lvs.log'),
                          result_path=str(work / 'lvs_result.json'))
            if not self.netlist_file or not file_exists(self.netlist_file):
                raise ValueError('Intended backend reference netlist unavailable: ' + str(self.netlist_file))
            if not file_exists(self.gds_file):
                raise ValueError('Final GDSII unavailable: ' + self.gds_file)
            if len(getattr(self, 'receipt_candidates', [])) > 1:
                raise ValueError('Ambiguous LVS configuration receipts: ' + ', '.join(self.receipt_candidates))
            data = json.loads(Path(receipt).read_text()) if receipt else {
                'schema': 'backend_physical_checks_v1',
                'build_directory': str(Path(self.gds_file).parent.parent), 'checks': {}}
            if not isinstance(data, dict) or data.get('schema') != 'backend_physical_checks_v1':
                raise ValueError('Unsupported LVS configuration receipt: ' + str(receipt))
            config = build_configuration(data['build_directory'])
            if receipt and data.get('configuration') != config:
                raise ValueError('Stale or mismatched LVS build configuration: ' + str(receipt))
            if not top or config['top'] != top or top != layout_top:
                raise ValueError('LVS backend, reference and layout top cells must agree')
            inputs = [fingerprint(self.gds_file), fingerprint(self.netlist_file)]
            result.update(gds=inputs[0], reference_netlist=inputs[1], top=top,
                          pg_mapping=config['pg_mapping'])
            checks = data.get('checks', {})
            supplied = checks.get('LVS', {}) if isinstance(checks, dict) else {}
            if not isinstance(supplied, dict):
                raise ValueError('Malformed LVS configuration record: ' + str(receipt))
            if supplied.get('tool', 'netgen') != 'netgen':
                raise ValueError('No execution adapter for configured LVS tool: ' + str(supplied['tool']))
            if Path(data['build_directory']).resolve() != Path(self.gds_file).parent.parent.resolve():
                raise ValueError('LVS receipt belongs to a different backend build')
            prerequisites = dict(supplied.get('prerequisites') or {})
            preparation = LVSInputPreparation(data['build_directory'], config, prerequisites, work)
            preparation.discover()
            preparation.verify_exports(self.gds_file, self.netlist_file)
            tools = prerequisites.get('tools') or {}
            if not isinstance(tools, dict):
                raise ValueError('Malformed configured LVS executable paths')
            prerequisites['tools'] = {name: shutil.which(tools.get(name) or name)
                                      for name in ('magic', 'netgen')}
            blockers = ['LVS executable unavailable: ' + str(tools.get(name) or name)
                        for name, executable in prerequisites['tools'].items() if not executable]
            prerequisites['blockers'] = blockers
            prerequisites['license'] = 'Magic/Netgen: open source; no license checkout required'
            result['prerequisites'] = prerequisites
            if blockers:
                raise ValueError('; '.join(blockers))
            prepared, ports, supplies = preparation.prepare_reference(self.netlist_file, top)
            physical_ports = preparation.prepare_ports(self.gds_file, layout_top, ports, supplies)
            result['input_preparation'] = {
                'reference': fingerprint(prepared),
                'reference_audit': fingerprint(work / 'reference_preparation.json'),
                'port_audit': fingerprint(work / 'port_preparation.json'),
                'original_inputs': preparation.inputs}
            # Capture actual inputs before tool execution, not just after it.
            inputs += [fingerprint(prerequisites[k]) for k in ('deck', 'magicrc')]
            inputs += preparation.inputs
            inputs += [fingerprint(prepared), fingerprint(work / 'reference_preparation.json'),
                       fingerprint(work / 'port_preparation.json')]
            inputs += config['files']
            result['failure_kind'] = 'execution_error'
            result['independently_executed'] = True
            native = preparation.run(self.gds_file, prepared, top, physical_ports)
            result['native_result'] = native
            for record in inputs:
                if fingerprint(record['path']) != record:
                    raise ValueError('LVS input changed during execution: ' + record['path'])
            for key in ('report', 'extracted_netlist', 'extraction_log', 'comparison_log'):
                path = Path(native[key]['path']).resolve()
                if path.parent != work.resolve():
                    raise ValueError('LVS output is not from this Agent 5 execution: ' + str(path))
            if native.get('returncode') != 0:
                raise ValueError('LVS comparison exited with code {}: {}'.format(
                    native.get('returncode'), work / 'comparison.log'))
            # Retain all receipt integrity checks, but require the completed
            # native final verdict rather than the legacy standalone match text.
            executed = dict(data, configuration=config, checks=dict(checks) if isinstance(checks, dict) else {})
            executed['checks']['LVS'] = dict(native, stage='final_postroute',
                                            gds=inputs[0], reference_netlist=inputs[1])
            evaluated_receipt = work / 'executed_physical_checks.json'
            evaluated_receipt.write_text(json.dumps(executed, indent=2) + '\n')
            evaluated = validate_physical_checks(str(evaluated_receipt), self.gds_file,
                                                 self.netlist_file, top, layout_top,
                                                 require_lvs_final=True)['LVS']
            result.update(evaluated)
            if result['status'] == 'PASS':
                result.update(failure_kind=None, reason='Fresh LVS tool execution confirms a unique layout/reference connectivity match')
            else:
                report = Path(native['report']['path']).read_text()
                mismatch = re.search(r'^[ \t]*Final result:\s*(?:Netlists|Circuits) do not match\.?[ \t]*$', report, re.M)
                connectivity = evaluated['reason'] == 'Extracted layout connectivity does not uniquely match reference netlist'
                result['failure_kind'] = 'layout_mismatch' if connectivity and mismatch else 'execution_error'
        except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as exc:
            result.update(status='FAIL', **{'pass': False, 'reason': str(exc)})
        result['finished_at'] = utc_now()
        if work is not None:
            try:
                Path(result['log_path']).write_text(json.dumps(result, indent=2) + '\n')
                Path(result['result_path']).write_text(json.dumps(result, indent=2) + '\n')
            except OSError as exc:
                result.update(status='FAIL', **{'pass': False, 'failure_kind': 'execution_error',
                                               'reason': 'Cannot save LVS execution evidence: ' + str(exc)})
        return result

    def validate(self, emit_status=True):
        if self.netlist_file:
            structure = StructureNetlistConsistencyAgent(
                self.netlist_file, self.required_modules, self.required_ports, self.top_module).run()
        else:
            structure = {'status': 'NOT_TESTED', 'pass': None, 'top_module': None,
                         'reason': 'No netlist supplied; only layout structure and supplied reports are inspected.'}
            if self.required_modules or self.required_ports or self.top_module:
                structure.update(status='ERROR', **{'pass': False,
                    'reason': 'Netlist top/module/port checks require --netlist; use --gds-top for layout-only selection.'})
        # By default require a matching top. Backend renaming is explicit via gds_top.
        layout = GDSIILayoutStructureConsistencyAgent(
            self.gds_file, self.required_cells, self.gds_top or structure.get('top_module'), self.gds_libraries).run()
        checks = {'netlist_structure': structure, 'gdsii_layout_structure': layout}
        checked = [row for row in checks.values() if row.get('status') != 'NOT_TESTED']
        if not all(os.path.isfile(p) for p in (self.netlist_file, self.gds_file) if p):
            status = 'ERROR'
        elif not layout.get('gds_available') or structure.get('status') == 'ERROR':
            status = 'ERROR'
        elif not all(row.get('pass') for row in checked):
            status = 'FAIL'
        else:
            status = 'PASS'
        backend_reports = [inspect_backend_report(p, structure.get('top_module'))
                           for p in self.collect_backend_reports()]
        if any(r['status'] == 'ERROR' for r in backend_reports):
            status = 'ERROR'
        elif status != 'ERROR' and any(r['status'] == 'FAIL' and any(
                c['gating'] and c['status'] == 'FAIL' and c['category'] != 'lvs_assertion'
                for c in r['checks']) for r in backend_reports):
            status = 'FAIL'
        receipt = self.physical_receipt()
        # Select native final-build reports independently of any backend receipt.
        # A temporary evaluation record reuses the existing strict validators.
        build = Path(self.gds_file).resolve().parent.parent
        try:
            config = build_configuration(build)
            qualify = self.lvs_helpers()['qualify_legacy']
            evidence = {'schema': 'backend_physical_checks_v1', 'build_directory': str(build),
                        'configuration': config, 'checks': {}}
            for name in ('DRC', 'STA'):
                row = {'stage': 'final_postroute'}
                evidence['checks'][name] = row
                try:
                    row.update(gds=fingerprint(self.gds_file),
                               reference_netlist=fingerprint(self.netlist_file))
                    if name == 'DRC':
                        row['rule_scope'] = config['required_drc_scope']
                        paths = [('drc', [build / 'reports' / (config['top'] + '.geom.rpt')])]
                    else:
                        paths = []
                        for mode in ('setup', 'hold'):
                            sources = [build / 'reports' / ('{}_{}_postroute.rpt'.format(mode, view))
                                       for view in config['required_views'][mode]]
                            if len(sources) == 1 and not sources[0].exists():
                                sources = [build / 'reports' / ('timing_postroute.rpt' if mode == 'setup' else 'hold_postroute.rpt')]
                            paths.append((mode, sources))
                    for mode, sources in paths:
                        records = []
                        for source in sources:
                            qualify(build, source, self.gds_file, self.netlist_file, mode, config['top'])
                            records.append(fingerprint(source))
                        if name == 'DRC':
                            row['report'] = records[0]
                        else:
                            row[mode] = records
                except (OSError, ValueError, KeyError, TypeError) as exc:
                    row['blockers'] = [str(exc)]
            with tempfile.TemporaryDirectory(prefix='agent5_final_reports_') as work:
                evaluation = Path(work) / 'final_reports.json'
                evaluation.write_text(json.dumps(evidence))
                physical = validate_physical_checks(str(evaluation), self.gds_file, self.netlist_file,
                                                   structure.get('top_module'), layout.get('gds_top'))
            for row in (physical['DRC'], physical['STA'], physical['STA']['setup'], physical['STA']['hold']):
                if row.get('evidence_path') == str(evaluation):
                    row['evidence_path'] = str(build / 'reports')
        except (OSError, ValueError, KeyError, TypeError) as exc:
            physical = complete_details({name: failure(exc, build / 'reports') for name in ('DRC', 'LVS', 'STA')})
        physical['LVS'] = self.execute_lvs(receipt, structure.get('top_module'), layout.get('gds_top'))
        if status != 'ERROR' and any(row['status'] != 'PASS' for row in physical.values()):
            status = 'FAIL'
        checks.update({k.lower(): v for k, v in physical.items()})
        result = {'schema_version': 1, 'agent': 'GDSII_Validation_Agent', 'status': status,
                'physical_checks': physical, 'physical_evidence_receipt': receipt,
                'check_statuses': {k: v['status'] for k, v in physical.items()},
                'backend_reports': backend_reports,
                'backend_evidence': summarize_backend_evidence(backend_reports),
                'needs_review': status != 'PASS',
                'failed_backend_reports': [r for r in backend_reports if r['status'] in ('FAIL', 'ERROR')],
                'unparsed_backend_reports': [r for r in backend_reports if r['status'] == 'NOT_TESTED'],
                'netlist_file': self.netlist_file, 'gds_file': self.gds_file,
                'gds_libraries': self.gds_libraries, 'checks': checks,
                'structural_checks_passed': all(row.get('pass') for row in checked),
                'coverage_limitations': (['No netlist supplied; netlist/layout correspondence was not checked.'] if not self.netlist_file else []) + [
                    'Netlist inspection uses a lightweight parser; it does not compile or simulate the design.',
                    'STA and DRC are backend-executed checks; Agent 5 executes and evaluates LVS for each validation.',
                    'DRC scope is recorded explicitly; imported Innovus technology rules do not imply foundry signoff.',
                    'Unsupported report content, timing completeness, protocol compliance and coverage require review.'],
                'allow_signoff': status == 'PASS'}
        result['status_lines'] = self.status_lines(result)
        if emit_status:
            print('\n'.join(result['status_lines']))
        return result

    def run(self):
        reporter = AgentReport('gdsii_validation', inputs=[os.path.dirname(self.gds_file)])
        reporter.step('structural_validation')
        self._lvs_output_parent = reporter.directory
        result = self.validate(emit_status=False)
        lvs_directory = result['physical_checks']['LVS'].get('output_directory')
        if lvs_directory:
            for source in sorted(Path(lvs_directory).iterdir()):
                if source.is_file():
                    reporter.artifact(str(source.relative_to(reporter.directory)), source=str(source))
        for index, entry in enumerate(result['backend_reports'], 1):
            path = entry['source']
            name = 'backend_reports/{:04d}_{}'.format(index, os.path.basename(path))
            if os.path.isfile(path):
                try:
                    reporter.artifact(name, source=path)
                    entry['artifact'] = reporter.data['artifacts'][name]
                except OSError as exc:
                    entry.update(status='ERROR', reason='Could not preserve report: ' + str(exc))
                    result['status'] = 'ERROR'
        result['failed_backend_reports'] = [r for r in result['backend_reports'] if r['status'] in ('FAIL', 'ERROR')]
        # Preserve the receipt and all native evidence it references, even when
        # the caller selected only the receipt through the existing --report API.
        try:
            if result['physical_evidence_receipt']:
                receipt = json.loads(Path(result['physical_evidence_receipt']).read_text())
                if not isinstance(receipt, dict):
                    receipt = {}
                def records(value):
                    if isinstance(value, dict):
                        if 'path' in value and 'sha256' in value:
                            yield value['path']
                        else:
                            for child in value.values():
                                yield from records(child)
                    elif isinstance(value, list):
                        for child in value:
                            yield from records(child)
                paths = [result['physical_evidence_receipt']] + list(records(receipt.get('configuration', {})))
                receipt_checks = receipt.get('checks', {})
                for row in (receipt_checks.values() if isinstance(receipt_checks, dict) else []):
                    if not isinstance(row, dict):
                        continue
                    paths.extend(records({k: v for k, v in row.items() if k not in ('gds', 'reference_netlist')}))
                for i, source in enumerate(dict.fromkeys(paths)):
                    if os.path.isfile(source):
                        reporter.artifact('physical_evidence/{:04d}_{}'.format(i, os.path.basename(source)), source=source)
        except (OSError, ValueError, TypeError) as exc:
            result['status'] = 'ERROR'
            result['evidence_preservation_error'] = str(exc)
        result['allow_signoff'] = result['status'] == 'PASS'
        result['needs_review'] = result['status'] != 'PASS'
        result['status_lines'] = self.status_lines(result)
        reporter.artifact('gdsii_validation_report.json', data=result)
        reporter.update(status=result['status'], verification_status=result['status'],
                        checks=result['checks'], backend_reports=result['backend_reports'],
                        backend_evidence=result['backend_evidence'], allow_signoff=result['allow_signoff'], needs_review=result['needs_review'],
                        physical_checks=result['physical_checks'], check_statuses=result['check_statuses'],
                        status_lines=result['status_lines'],
                        failed_backend_reports=result['failed_backend_reports'],
                        unparsed_backend_reports=result['unparsed_backend_reports'], coverage_limitations=result['coverage_limitations'],
                        exit_code=0 if result['status'] == 'PASS' else 1,
                        finished_at=utc_now(), failure_stage=None if result['status'] == 'PASS' else 'validation')
        self.report_path = os.path.join(reporter.directory, 'gdsii_validation_report.json')
        print('\n'.join(result['status_lines']))
        return result


# Compatibility for Python callers while using the new module filename.
Validation2Agent = GDSIIValidationAgent


def discover_backend_inputs(folder, netlist_file=None, gds_file=None, gds_libraries=None):
    """Discover one artifact pair, never guess between multiple designs."""
    folder = os.path.abspath(folder)
    if not os.path.isdir(folder):
        raise ValueError('Backend directory does not exist: ' + folder)
    layouts, netlists, reports = [], [], []
    libraries = {os.path.realpath(p) for p in gds_libraries or []}
    for root, dirs, files in os.walk(folder):
        dirs[:] = sorted(d for d in dirs if d not in ('verification_reports', '.git', '__pycache__'))
        for name in sorted(files):
            path = os.path.join(root, name)
            suffix = os.path.splitext(name)[1].lower()
            if os.path.realpath(path) in libraries:
                continue
            if suffix in ('.gds', '.gdsii'):
                layouts.append(path)
            elif suffix in ('.v', '.sv'):
                netlists.append(path)
            elif suffix in ('.rpt', '.log', '.txt', '.json', '.xml', '.html', '.htm', '.csv', '.pdf'):
                reports.append(path)
    if not gds_file:
        if len(layouts) != 1:
            raise ValueError('Expected one GDS/GDSII file, found {}. Select the layout with --gds. Candidates: {}'.format(len(layouts), ', '.join(layouts)))
        gds_file = layouts[0]
    if not netlist_file:
        if len(netlists) > 1:
            raise ValueError('Multiple Verilog files found; select the matching netlist with --netlist: ' + ', '.join(netlists))
        netlist_file = netlists[0] if netlists else None
    return netlist_file, gds_file, reports


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('backend_dir', nargs='?', help='Discover layout, optional netlist, and reports in this directory')
    parser.add_argument('--netlist', dest='netlist_file')
    parser.add_argument('--gds', dest='gds_file')
    parser.add_argument('--report', action='append', dest='reports', help='Backend report file; repeat for any number of reports')
    parser.add_argument('--reports-dir', action='append', dest='report_dirs', help='Recursively ingest a backend report directory; repeat as needed')
    parser.add_argument('--top', dest='top_module', help='Netlist top; required if inference is ambiguous')
    parser.add_argument('--gds-library', action='append', dest='gds_libraries', help='Additional standard-cell or macro GDS library; repeat as needed')
    parser.add_argument('--gds-top', help='Layout top if renamed by the backend')
    parser.add_argument('--require-module', action='append', dest='required_modules')
    parser.add_argument('--require-port', action='append', dest='required_ports')
    parser.add_argument('--require-cell', action='append', dest='required_cells')
    options = vars(parser.parse_args())
    folder = options.pop('backend_dir')
    if folder:
        try:
            netlist, gds, reports = discover_backend_inputs(folder, options['netlist_file'], options['gds_file'], options['gds_libraries'])
        except ValueError as exc:
            parser.error(str(exc))
        options.update(netlist_file=netlist, gds_file=gds,
                       reports=list(dict.fromkeys((options['reports'] or []) + reports)))
    if not options['gds_file']:
        parser.error('Supply a backend directory or --gds FILE')
    validator = GDSIIValidationAgent(**options)
    result = validator.run()
    print(json.dumps(result, indent=2))
    print('Report: ' + validator.report_path)
    return 0 if result['status'] == 'PASS' else 1


if __name__ == '__main__':
    raise SystemExit(main())
