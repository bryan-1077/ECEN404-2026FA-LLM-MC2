#!/usr/bin/env python3
import argparse
import os
import re
import shutil
import tempfile
import zipfile
from pathlib import Path
from typing import Dict, List, Optional, Tuple


RTL_EXTENSIONS = {".sv", ".v", ".svh", ".vh", ".pkg"}
SOURCE_EXTENSIONS = {".sv", ".v"}
HEADER_EXTENSIONS = {".svh", ".vh", ".pkg"}

TESTBENCH_NAME_PATTERNS = [
    re.compile(r"(^|[_-])(tb|testbench|unit_test|svunit|bench)([_-]|$)", re.IGNORECASE),
    re.compile(r"(^|[_-])sim([_-]|$)", re.IGNORECASE),
]

MODULE_KEYWORDS = {
    "input",
    "output",
    "inout",
    "logic",
    "wire",
    "reg",
    "signed",
    "unsigned",
    "var",
    "tri",
    "supply0",
    "supply1",
    "bit",
}

DEFAULT_GENUS_TCL = """# Auto-generated generic Genus Tcl
if {![info exists ::env(GENUS_LIBS)] || [string trim $::env(GENUS_LIBS)] eq ""} {
    puts "ERROR: Set GENUS_LIBS to one or more SKY130A .lib files before running Genus."
    exit 2
}

set TOP "__TOP__"
set FILELIST [file normalize "./filelist_genus.f"]
set SDC [file normalize "./constraints/mc_genus.sdc"]
set OUTDIR [file normalize "./../build_genus_mc"]

file mkdir $OUTDIR
file mkdir $OUTDIR/reports
file mkdir $OUTDIR/results

set lib_list [split $::env(GENUS_LIBS)]
set PREPDIR [file dirname $FILELIST]
set_db init_hdl_search_path [list $PREPDIR [file join $PREPDIR rtl]]
set_db init_lib_search_path [list [file dirname [lindex $lib_list 0]]]
set_db library $lib_list
set_db hdl_language sv
set_db information_level 7
set_db hdl_append_generic_ports 0
set_db hdl_resolve_parameterized_instance_with_structural_module true
catch {set_db hdl_track_filename_row_col true}

puts "TOP      = $TOP"
puts "FILELIST = $FILELIST"
puts "SDC      = $SDC"
puts "OUTDIR   = $OUTDIR"
puts "LIBS     = $lib_list"

read_hdl -sv -f $FILELIST
elaborate $TOP
check_design -unresolved > $OUTDIR/reports/check_unresolved_pre_sdc.rpt

if {[file exists $SDC]} {
    read_sdc $SDC
} else {
    puts "WARNING: SDC file not found; continuing without constraints"
}

set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium

syn_generic
syn_map
syn_opt

report_qor > $OUTDIR/reports/qor.rpt
report_area > $OUTDIR/reports/area.rpt
report_timing -max_paths 20 > $OUTDIR/reports/timing.rpt
report_power > $OUTDIR/reports/power.rpt
report_gates > $OUTDIR/reports/gates.rpt
check_design > $OUTDIR/reports/check_design_post_syn.rpt
report_messages > $OUTDIR/reports/messages.rpt

write_hdl > $OUTDIR/results/${TOP}_mapped.v
write_sdc > $OUTDIR/results/${TOP}_mapped.sdc
write_design -innovus -base_name $OUTDIR/results/${TOP}

puts "Genus run complete."
exit
"""


def write_text(path_obj: Path, text: str) -> None:
    path_obj.parent.mkdir(parents=True, exist_ok=True)
    path_obj.write_text(text, encoding="utf-8")


def normalize_newlines(text: str) -> str:
    return text.replace("\r\n", "\n").replace("\r", "\n")


def strip_line_comments(text: str) -> str:
    return re.sub(r"//.*", "", text)


def strip_block_construct(text: str, start_kw: str, end_kw: str) -> str:
    pattern = re.compile(
        r"(?is)^\s*" + re.escape(start_kw) + r"\b.*?^\s*" + re.escape(end_kw) + r"\b.*?$",
        re.MULTILINE,
    )
    return pattern.sub("", text)


def sanitize_sv(text: str) -> str:
    text = normalize_newlines(text)
    text = strip_block_construct(text, "sequence", "endsequence")
    text = strip_block_construct(text, "property", "endproperty")
    text = re.sub(r"(?is)assert\s+property\s*\(.*?\)\s*;", "", text)
    text = re.sub(r"(?is)cover\s+property\s*\(.*?\)\s*;", "", text)
    text = re.sub(r"(?is)assume\s+property\s*\(.*?\)\s*;", "", text)
    text = re.sub(r"(?im)^\s*`define\s+DPRINT\b.*$", "`define DPRINT", text)
    text = re.sub(r"(?im)^\s*`DPRINT\b.*$", "", text)
    text = re.sub(r"(?im)^.*\$(display|strobe|monitor)\s*\(.*$", "", text)
    text = re.sub(r"(?is)assert\s*\(.*?\)\s*else\s*\$(warning|error|fatal)\s*\(.*?\)\s*;", "", text)
    text = re.sub(r"(?im)^\s*else\s+\$(warning|error|fatal)\s*\(.*?\)\s*;\s*$", "", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text


def extract_or_copy_input(input_path: str, staging_dir: Path) -> None:
    input_path_obj = Path(input_path).expanduser().resolve()
    if not input_path_obj.exists():
        raise RuntimeError(f"Input not found: {input_path_obj}")

    if input_path_obj.is_dir():
        if staging_dir.exists():
            shutil.rmtree(staging_dir)
        shutil.copytree(input_path_obj, staging_dir)
        return

    if input_path_obj.suffix.lower() == ".zip":
        if staging_dir.exists():
            shutil.rmtree(staging_dir)
        staging_dir.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(input_path_obj, "r") as zf:
            zf.extractall(staging_dir)
        return

    raise RuntimeError(f"Input must be a directory or a .zip file: {input_path_obj}")


def discover_root(search_root: Path) -> Path:
    rtl_files = [p for p in search_root.rglob("*") if p.is_file() and p.suffix.lower() in RTL_EXTENSIONS]
    if not rtl_files:
        raise RuntimeError(f"Could not find any RTL files under {search_root}")

    candidate_dirs = sorted({p.parent for p in rtl_files}, key=lambda p: (len(p.parts), str(p)))
    best_dir = search_root
    best_score = -1
    for cand in candidate_dirs:
        local_files = [p for p in cand.rglob("*") if p.is_file() and p.suffix.lower() in RTL_EXTENSIONS]
        score = len(local_files)
        if score > best_score:
            best_score = score
            best_dir = cand
    return best_dir


def extract_names(pattern: str, text: str) -> List[str]:
    return re.findall(pattern, text, flags=re.MULTILINE)


def detect_macros(text: str) -> List[str]:
    found = set()
    for m in re.finditer(r"(?m)^\s*`(?:ifdef|ifndef|elsif)\s+([A-Za-z_][A-Za-z0-9_]*)", text):
        found.add(m.group(1))
    return sorted(found)


def is_probable_testbench(path_obj: Path, text: str, module_names: List[str]) -> Tuple[bool, str]:
    name = path_obj.stem
    for pattern in TESTBENCH_NAME_PATTERNS:
        if pattern.search(name):
            return True, "filename matches testbench pattern"
    if "svunit_pkg" in text:
        return True, "svunit test file"
    if module_names and all(re.search(r"(tb|test|bench)", mod, re.IGNORECASE) for mod in module_names):
        return True, "module name matches testbench pattern"
    return False, ""


def refine_testbench_exclusions(file_infos: List[dict]) -> None:
    for info in file_infos:
        if info["excluded"] or not info["modules"]:
            continue

        has_finish_or_stop = bool(re.search(r"(?m)\$(finish|stop)\b", info["text"]))
        if not (info["has_initial"] or has_finish_or_stop):
            continue

        any_directional_ports = False
        any_interface_ports = False
        for mod in info["modules"]:
            ports = info["module_ports"].get(mod, {"input": [], "output": [], "inout": []})
            if ports["input"] or ports["output"] or ports["inout"]:
                any_directional_ports = True
            if info["module_has_interface_ports"].get(mod, False):
                any_interface_ports = True

        # Keep this conservative: only exclude wrapper-style modules that have
        # no design-visible ports and contain obvious simulation control.
        if not any_directional_ports and not any_interface_ports:
            info["excluded"] = True
            if has_finish_or_stop:
                info["exclusion_reason"] = "verification-style wrapper with no design ports and $finish/$stop"
            else:
                info["exclusion_reason"] = "verification-style wrapper with no design ports and initial block"


def parse_header_ports(header_text: str) -> Dict[str, List[str]]:
    ports = {"input": [], "output": [], "inout": []}
    for raw_line in header_text.splitlines():
        line = strip_line_comments(raw_line).strip()
        if not line or line.startswith("`"):
            continue
        direction = None
        for keyword in ("input", "output", "inout"):
            if re.search(r"\b" + keyword + r"\b", line):
                direction = keyword
                break
        if not direction:
            continue

        work = re.sub(r"\[[^\]]*\]", " ", line)
        work = work.replace("(", " ").replace(")", " ").rstrip(",").strip()
        pieces = [piece.strip() for piece in work.split(",") if piece.strip()]
        for piece in pieces:
            tokens = re.findall(r"[A-Za-z_][A-Za-z0-9_$]*", piece)
            tokens = [tok for tok in tokens if tok not in MODULE_KEYWORDS]
            if not tokens:
                continue
            name = tokens[-1]
            if name not in ports[direction]:
                ports[direction].append(name)
    return ports


def extract_module_header(text: str, module_name: str) -> str:
    text = normalize_newlines(text)
    match = re.search(r"\bmodule\s+" + re.escape(module_name) + r"\b", text)
    if not match:
        return ""

    idx = match.end()
    n = len(text)
    while idx < n and text[idx].isspace():
        idx += 1

    if idx < n and text[idx] == "#":
        idx += 1
        while idx < n and text[idx].isspace():
            idx += 1
        if idx < n and text[idx] == "(":
            depth = 0
            while idx < n:
                if text[idx] == "(":
                    depth += 1
                elif text[idx] == ")":
                    depth -= 1
                    if depth == 0:
                        idx += 1
                        break
                idx += 1

    while idx < n and text[idx].isspace():
        idx += 1
    if idx >= n or text[idx] != "(":
        return ""

    start = idx + 1
    depth = 1
    idx += 1
    while idx < n and depth > 0:
        if text[idx] == "(":
            depth += 1
        elif text[idx] == ")":
            depth -= 1
        idx += 1

    if depth != 0:
        return ""
    return text[start : idx - 1]


def count_instantiations(text: str, known_modules: List[str], self_modules: List[str]) -> int:
    body = re.sub(r"(?s)\bmodule\b.*?\bendmodule\b", lambda m: m.group(0), normalize_newlines(text))
    count = 0
    for mod in known_modules:
        if mod in self_modules:
            continue
        pattern = re.compile(
            r"\b" + re.escape(mod) + r"\b\s*(?:#\s*\([^;]*?\)\s*)?[A-Za-z_][A-Za-z0-9_$]*\s*\(",
            re.MULTILINE | re.DOTALL,
        )
        count += len(pattern.findall(body))
    return count


def choose_top(file_infos: List[dict], explicit_top: Optional[str]) -> Tuple[str, List[Tuple[int, str]]]:
    referenced = set()
    module_referrers = {}
    for info in file_infos:
        for ref in info["references"]:
            referenced.add(ref)
            module_referrers.setdefault(ref, []).append(info)

    scored = []
    for info in file_infos:
        if info["excluded"]:
            continue
        for mod in info["modules"]:
            ports = info["module_ports"].get(mod, {"input": [], "output": [], "inout": []})
            has_interface_ports = info["module_has_interface_ports"].get(mod, False)
            out_count = len(ports["output"]) + len(ports["inout"])
            port_count = len(ports["input"]) + out_count
            score = 0
            referrers = module_referrers.get(mod, [])
            if (mod not in referenced) or all(ref["excluded"] or ref["has_initial"] for ref in referrers):
                score += 100
            name = mod.lower()
            stem = info["relpath"].stem.lower()
            if re.search(r"(tb|test|bench|unit)", name) or re.search(r"(tb|test|bench|unit)", stem):
                score -= 200
            if info["has_initial"]:
                score -= 60
            if out_count == 0 and not has_interface_ports:
                score -= 40
            if name.endswith("_top") or name == "top":
                score += 25
            if "top" in name:
                score += 10
            if "ctrl" in name or "controller" in name:
                score += 20
            if has_interface_ports:
                score += 25
            score += port_count
            score += 3 * info["instantiation_count"]
            scored.append((score, mod))

    scored.sort(key=lambda item: (-item[0], item[1]))

    if explicit_top:
        return explicit_top, scored
    if scored:
        return scored[0][1], scored
    raise RuntimeError("Could not infer a top module from the discovered RTL files")


def detect_clocks_and_resets(top_ports: Dict[str, List[str]], explicit_clocks: List[str]) -> Tuple[List[Tuple[str, str]], List[str]]:
    inputs = top_ports.get("input", [])
    resets = []
    clocks = []

    for name in inputs:
        lower = name.lower()
        if re.search(r"(^|_)(rst|reset|areset)(_|$)", lower) or lower.endswith("resetn") or lower.endswith("rst_n") or lower.endswith("aresetn"):
            resets.append(name)

    explicit_map = {}
    for item in explicit_clocks:
        if "=" not in item:
            raise RuntimeError(f"Clock override must use name=period_ns format: {item}")
        name, period = item.split("=", 1)
        explicit_map[name.strip()] = period.strip()

    for name in inputs:
        lower = name.lower()
        if name in explicit_map:
            clocks.append((name, explicit_map[name]))
            continue
        if name in resets:
            continue
        if not re.search(r"(clk|clock|aclk)", lower):
            continue
        if lower.endswith("_n") and lower[:-2] + "_p" in inputs:
            continue
        period = "2.500" if ("2x" in lower or "double" in lower) else "5.000"
        #changes our internal clock frequency
        #current max: 195MHz
        #testing at: 200MHz

        clocks.append((name, period))

    for name, period in explicit_map.items():
        if (name, period) not in clocks:
            clocks.append((name, period))

    return clocks, resets


def make_generic_sdc(top_ports: Dict[str, List[str]], clocks: List[Tuple[str, str]], resets: List[str]) -> str:
    inouts = top_ports.get("inout", [])
    clock_names = [name for name, _period in clocks]

    lines = []
    lines.append("# Auto-generated generic block-level SDC for Genus bring-up")
    lines.append("# Review and refine this file before signoff timing work.")
    lines.append("")

    if clocks:
        for name, period in clocks:
            lines.append(f"create_clock -name {name} -period {period} [get_ports {name}]")
            lines.append(f"set_clock_uncertainty 0.10 [get_clocks {name}]")
    else:
        lines.append("# No clock-like input ports were auto-detected.")
        lines.append("# Add create_clock commands here if needed.")
    lines.append("")

    if resets:
        for name in resets:
            lines.append(f"set_false_path -from [get_ports {name}]")
    else:
        lines.append("# No reset-like input ports were auto-detected.")
    lines.append("")

    if inouts:
        port_list = " ".join(inouts)
        lines.append(f"set bidir_ports [get_ports -quiet {{{port_list}}}]")
    else:
        lines.append("set bidir_ports {}")
    if resets:
        lines.append(f"set reset_ports [get_ports -quiet {{{' '.join(resets)}}}]")
    else:
        lines.append("set reset_ports {}")
    if clock_names:
        lines.append(f"set clock_ports [get_ports -quiet {{{' '.join(clock_names)}}}]")
    else:
        lines.append("set clock_ports {}")
    lines.append("set excluded_inputs  [add_to_collection $clock_ports $reset_ports]")
    lines.append("set excluded_outputs $bidir_ports")
    lines.append("set timed_inputs  [remove_from_collection [all_inputs]  $excluded_inputs]")
    lines.append("set timed_outputs [remove_from_collection [all_outputs] $excluded_outputs]")
    lines.append("")
    if clocks:
        primary_clock = clocks[0][0]
        lines.append(f"if {{[sizeof_collection $timed_inputs] > 0}} {{ set_input_delay 0.0 -clock {primary_clock} $timed_inputs }}")
        lines.append(f"if {{[sizeof_collection $timed_outputs] > 0}} {{ set_output_delay 0.0 -clock {primary_clock} $timed_outputs }}")
    else:
        lines.append("# No input/output delays applied because no clock was auto-detected.")
    lines.append("")
    lines.append("# Note:")
    lines.append("# - inout ports are excluded from generic IO timing here")
    lines.append("# - interface/PHY-specific timing should be modeled explicitly later")
    lines.append("")
    return "\n".join(lines) + "\n"


def write_filelist(outdir: Path, file_infos: List[dict], defines: List[str]) -> None:
    include_dirs = {"./rtl"}
    compile_entries = []

    def sort_key(info: dict) -> Tuple[int, str]:
        if info["packages"]:
            group = 0
        elif info["interfaces"]:
            group = 1
        else:
            group = 2
        return (group, str(info["relpath"]).lower())

    for info in sorted(file_infos, key=sort_key):
        if info["excluded"]:
            continue
        include_dirs.add("./rtl/" + str(info["relpath"].parent).replace("\\", "/").rstrip("/"))
        if info["ext"] in SOURCE_EXTENSIONS:
            compile_entries.append("./rtl/" + str(info["relpath"]).replace("\\", "/"))

    lines = []
    for inc in sorted(d for d in include_dirs if d and d != "./rtl/."):
        lines.append(f"+incdir+{inc}")
    if defines:
        lines.append("+define+" + "+".join(defines))
    lines.extend(compile_entries)
    write_text(outdir / "filelist_genus.f", "\n".join(lines) + "\n")


def copy_and_analyze_sources(src_root: Path, rtl_dir: Path) -> List[dict]:
    file_infos = []

    for path_obj in sorted(src_root.rglob("*")):
        if not path_obj.is_file():
            continue
        if path_obj.suffix.lower() not in RTL_EXTENSIONS:
            continue
        if "__MACOSX" in path_obj.parts or path_obj.name.startswith("._"):
            continue

        relpath = path_obj.relative_to(src_root)
        text = path_obj.read_text(encoding="utf-8", errors="ignore")
        sanitized = sanitize_sv(text)
        packages = extract_names(r"(?m)^\s*package\s+([A-Za-z_][A-Za-z0-9_$]*)", sanitized)
        interfaces = extract_names(r"(?m)^\s*interface\s+([A-Za-z_][A-Za-z0-9_$]*)", sanitized)
        modules = extract_names(r"(?m)^\s*module\s+([A-Za-z_][A-Za-z0-9_$]*)", sanitized)
        excluded, reason = is_probable_testbench(path_obj, sanitized, modules)

        dst = rtl_dir / relpath
        write_text(dst, sanitized)

        file_infos.append(
            {
                "src": path_obj,
                "dst": dst,
                "relpath": relpath,
                "ext": path_obj.suffix.lower(),
                "text": sanitized,
                "packages": packages,
                "interfaces": interfaces,
                "modules": modules,
                "excluded": excluded,
                "exclusion_reason": reason,
                "has_initial": bool(re.search(r"(?m)^\s*initial\b", sanitized)),
                "has_inout": bool(re.search(r"(?m)\binout\b", sanitized)),
                "macros": detect_macros(text),
                "module_ports": {},
                "module_has_interface_ports": {},
                "references": set(),
                "instantiation_count": 0,
            }
        )

    known_modules = sorted({mod for info in file_infos for mod in info["modules"]})
    for info in file_infos:
        for mod in info["modules"]:
            header = extract_module_header(info["text"], mod)
            if header:
                info["module_ports"][mod] = parse_header_ports(header)
                info["module_has_interface_ports"][mod] = bool(re.search(r"\binterface\b", header))
        info["references"] = set()
        for mod in known_modules:
            if mod in info["modules"]:
                continue
            pattern = re.compile(
                r"\b" + re.escape(mod) + r"\b\s*(?:#\s*\([^;]*?\)\s*)?[A-Za-z_][A-Za-z0-9_$]*\s*\(",
                re.MULTILINE | re.DOTALL,
            )
            if pattern.search(info["text"]):
                info["references"].add(mod)
        info["instantiation_count"] = len(info["references"])

    refine_testbench_exclusions(file_infos)
    return file_infos


def write_readme(
    outdir: Path,
    top_module: str,
    file_infos: List[dict],
    scored_candidates: List[Tuple[int, str]],
    clocks: List[Tuple[str, str]],
    resets: List[str],
    user_defines: List[str],
) -> None:
    included = [info for info in file_infos if not info["excluded"] and info["ext"] in SOURCE_EXTENSIONS]
    excluded = [info for info in file_infos if info["excluded"]]
    interfaces = sorted({name for info in included for name in info["interfaces"]})
    packages = sorted({name for info in included for name in info["packages"]})
    detected_macros = sorted({macro for info in included for macro in info["macros"]})

    notes = []
    notes.append("Prepared for generic Cadence Genus synthesis.")
    notes.append("")
    notes.append(f"Top module: {top_module}")
    notes.append("")
    notes.append("This prep flow is intentionally generic:")
    notes.append("  - copies RTL recursively")
    notes.append("  - strips SVA/property/sequence constructs")
    notes.append("  - strips debug system tasks like $display/$strobe/$monitor")
    notes.append("  - preserves packages, interfaces, and module hierarchy")
    notes.append("  - excludes obvious unit-test / testbench files when detected")
    notes.append("")
    notes.append(f"Included synthesizable source files: {len(included)}")
    if packages:
        notes.append("Packages:")
        for name in packages:
            notes.append(f"  - {name}")
    if interfaces:
        notes.append("Interfaces:")
        for name in interfaces:
            notes.append(f"  - {name}")
    notes.append("")
    notes.append("Top candidates:")
    for score, name in scored_candidates[:8]:
        notes.append(f"  - {name} (score {score})")
    notes.append("")
    if clocks:
        notes.append("Detected clock ports:")
        for name, period in clocks:
            notes.append(f"  - {name}: {period} ns")
    else:
        notes.append("Detected clock ports: none")
    if resets:
        notes.append("Detected reset ports:")
        for name in resets:
            notes.append(f"  - {name}")
    else:
        notes.append("Detected reset ports: none")
    notes.append("")
    notes.append("Preprocessor macros detected in source:")
    if detected_macros:
        for macro in detected_macros:
            notes.append(f"  - {macro}")
    else:
        notes.append("  - none")
    if user_defines:
        notes.append("User-enabled macros:")
        for macro in user_defines:
            notes.append(f"  - {macro}")
    notes.append("")
    if excluded:
        notes.append("Excluded files:")
        for info in excluded:
            notes.append(f"  - {info['relpath']}: {info['exclusion_reason']}")
        notes.append("")
    notes.append("Notes:")
    notes.append("  - If the inferred top is wrong, rerun with --top <module_name>.")
    notes.append("  - If the design depends on `ifdef features, rerun with --define NAME.")
    notes.append("  - The generated mc_genus.sdc is only a starting point.")
    notes.append("  - Interface-heavy designs may still need project-specific constraint or wrapper work.")
    notes.append("")
    notes.append("Typical next step:")
    notes.append(f"  python3 run_genus_netlist.py --builddir {outdir.name} --top {top_module}")
    write_text(outdir / "README_prepared.txt", "\n".join(notes) + "\n")
    write_text(outdir / "top_module.txt", top_module + "\n")


def main() -> None:
    parser = argparse.ArgumentParser(description="Prepare generic RTL for Cadence Genus synthesis")
    parser.add_argument("--input", default="MemoryController.zip", help="Path to RTL zip or extracted RTL directory")
    parser.add_argument("--outdir", default="build_prep_generic", help="Output prep directory")
    parser.add_argument("--top", default=None, help="Optional top module override")
    parser.add_argument(
        "--define",
        action="append",
        default=[],
        help="Enable a Verilog/SystemVerilog macro in the generated filelist; may be repeated",
    )
    parser.add_argument(
        "--clock",
        action="append",
        default=[],
        help="Explicit clock override in name=period_ns format; may be repeated",
    )
    args = parser.parse_args()

    outdir = Path(args.outdir).expanduser().resolve()
    if outdir.exists():
        shutil.rmtree(outdir)
    outdir.mkdir(parents=True, exist_ok=True)
    rtl_dir = outdir / "rtl"
    rtl_dir.mkdir(parents=True, exist_ok=True)
    (outdir / "constraints").mkdir(parents=True, exist_ok=True)

    temp_dir_obj = None
    try:
        temp_dir_obj = tempfile.TemporaryDirectory(prefix="genus_prep_universal_")
        staging_dir = Path(temp_dir_obj.name) / "staging"
        extract_or_copy_input(args.input, staging_dir)
        src_root = discover_root(staging_dir)

        file_infos = copy_and_analyze_sources(src_root, rtl_dir)
        top_module, scored_candidates = choose_top(file_infos, args.top)

        top_info = None
        for info in file_infos:
            if top_module in info["module_ports"]:
                top_info = info
                break
        if top_info is None:
            raise RuntimeError(f"Could not locate parsed port information for top module {top_module}")

        top_ports = top_info["module_ports"][top_module]
        clocks, resets = detect_clocks_and_resets(top_ports, args.clock)

        write_filelist(outdir, file_infos, args.define)
        write_text(outdir / "constraints" / "mc_genus.sdc", make_generic_sdc(top_ports, clocks, resets))
        write_text(outdir / "run_genus_mc.tcl", DEFAULT_GENUS_TCL.replace("__TOP__", top_module))
        write_readme(outdir, top_module, file_infos, scored_candidates, clocks, resets, args.define)

        print(f"Prepared universal Genus RTL in: {outdir}")
        print(f"Detected top module: {top_module}")
        print(f"Genus filelist: {outdir / 'filelist_genus.f'}")
        print(f"Genus SDC: {outdir / 'constraints' / 'mc_genus.sdc'}")
    finally:
        if temp_dir_obj is not None:
            temp_dir_obj.cleanup()


if __name__ == "__main__":
    main()
