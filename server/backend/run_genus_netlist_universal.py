#!/usr/bin/env python3
import argparse
import re
import subprocess
import sys
from pathlib import Path

DEFAULT_PDK_ROOT = Path("/mnt/nfs-scratch/ECEN_403-404/ddr4_capstone/sky130A")

PREFERRED_LIB_BASENAMES = [
    "sky130_fd_sc_hd__tt_025C_1v80.lib",
    "sky130_fd_sc_hd__tt_100C_1v80.lib",
    "sky130_fd_sc_hd__ss_100C_1v60.lib",
    "sky130_fd_sc_hd__ff_n40C_1v95.lib",
]

DEFAULT_GENUS_BIN = "/opt/coe/cadence/DDI231/bin/genus"
DEFAULT_CDS_LIC_FILE = "5280@coe-vtls2.engr.tamu.edu"
DEFAULT_LM_LICENSE_FILE = "5280@coe-vtls2.engr.tamu.edu"
SOURCE_SUFFIXES = {".sv", ".v"}


def run_bash(cmd, logfile, cwd=None):
    print("\n[RUN]\n{0}\n".format(cmd))
    logfile.parent.mkdir(parents=True, exist_ok=True)

    proc = subprocess.Popen(
        ["bash", "-lc", cmd],
        cwd=str(cwd) if cwd else None,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        universal_newlines=True,
        bufsize=1,
    )

    with logfile.open("w", encoding="utf-8", errors="ignore") as f:
        for line in proc.stdout:
            sys.stdout.write(line)
            f.write(line)

    rc = proc.wait()
    if rc != 0:
        raise RuntimeError(
            "Command failed with exit code {0}. See log: {1}".format(rc, logfile)
        )


def validate_builddir(builddir):
    d = Path(builddir).expanduser().resolve()
    if not d.is_dir():
        raise SystemExit("Build directory not found: {0}".format(d))
    if not (d / "filelist_genus.f").exists():
        raise SystemExit("filelist_genus.f not found in: {0}".format(d))
    return d


def find_prepared_builddir(explicit_builddir=None):
    if explicit_builddir:
        return validate_builddir(explicit_builddir)

    cwd = Path.cwd().resolve()
    if (cwd / "filelist_genus.f").exists():
        return cwd

    candidates = []
    for cand in sorted(cwd.iterdir()):
        if cand.is_dir() and (cand / "filelist_genus.f").exists():
            candidates.append(cand.resolve())

    if not candidates:
        raise SystemExit(
            "Could not auto-find a prepared Genus directory. "
            "Run this from a prep directory or pass --builddir."
        )

    if len(candidates) == 1:
        return candidates[0]

    preferred = [cand for cand in candidates if cand.name.startswith("build_prep")]
    if len(preferred) == 1:
        return preferred[0]

    names = "\n  - ".join(str(c) for c in candidates)
    raise SystemExit(
        "Found multiple prepared Genus directories. Pass --builddir explicitly:\n  - {0}".format(names)
    )


def parse_top_from_readme(readme_path):
    if not readme_path.exists():
        return None

    txt = readme_path.read_text(errors="ignore")
    patterns = [
        r"Top\s*(?:module)?\s*[:=]\s*([A-Za-z_][A-Za-z0-9_$]*)",
        r"generated\s+([A-Za-z_][A-Za-z0-9_$]*)\.sv\s+as\s+the\s+synthesis\s+top",
    ]
    for pattern in patterns:
        match = re.search(pattern, txt, flags=re.IGNORECASE)
        if match:
            return match.group(1)
    return None


def parse_top_from_filelist(builddir):
    filelist = builddir / "filelist_genus.f"
    for raw_line in reversed(filelist.read_text(errors="ignore").splitlines()):
        line = raw_line.strip()
        if not line or line.startswith("+"):
            continue
        rel_path = line.split()[0]
        stem = Path(rel_path).stem
        if Path(rel_path).suffix.lower() in SOURCE_SUFFIXES and stem:
            return stem
    return None


def choose_top(builddir, explicit_top=None):
    if explicit_top:
        return explicit_top

    top_file = builddir / "top_module.txt"
    if top_file.exists():
        top_name = top_file.read_text(errors="ignore").strip()
        if top_name:
            return top_name

    top_from_readme = parse_top_from_readme(builddir / "README_prepared.txt")
    if top_from_readme:
        return top_from_readme

    top_from_filelist = parse_top_from_filelist(builddir)
    if top_from_filelist:
        return top_from_filelist

    raise SystemExit(
        "Could not determine the top module from {0}. Pass --top explicitly.".format(builddir)
    )


def find_sdc(builddir, explicit_sdc=None):
    if explicit_sdc:
        p = Path(explicit_sdc).expanduser().resolve()
        if not p.exists():
            raise SystemExit("SDC not found: {0}".format(p))
        return p

    candidates = [
        builddir / "constraints" / "mc_genus.sdc",
        builddir / "mc_genus.sdc",
    ]
    for p in candidates:
        if p.exists():
            return p
    return None


def is_valid_sky130a_lib(path_obj):
    s = str(path_obj)
    return "/sky130A/" in s and s.endswith(".lib")


def find_liberty(explicit_liberty=None):
    if explicit_liberty:
        p = Path(explicit_liberty).expanduser().resolve()
        if not p.exists():
            raise SystemExit("Liberty not found: {0}".format(p))
        if not is_valid_sky130a_lib(p):
            raise SystemExit(
                "Liberty must be a SKY130A .lib under a /sky130A/ path: {0}".format(p)
            )
        return p

    root = DEFAULT_PDK_ROOT
    if not root.exists():
        raise SystemExit("Could not find SKY130A PDK root: {0}. Pass --liberty explicitly.".format(root))

    matches = []
    for p in root.glob("libs.ref/sky130_fd_sc_hd/lib/*.lib"):
        if is_valid_sky130a_lib(p):
            matches.append(p)

    if not matches:
        raise SystemExit("Could not find a SKY130A liberty under {0}".format(root))

    pref_rank = {name: idx for idx, name in enumerate(PREFERRED_LIB_BASENAMES)}
    matches = sorted(matches, key=lambda p: (pref_rank.get(p.name, 999), p.name, str(p)))
    return matches[0]


def find_genus(explicit_genus=None):
    if explicit_genus:
        p = Path(explicit_genus).expanduser().resolve()
        if not p.exists():
            raise SystemExit("Genus executable not found: {0}".format(p))
        return p

    p = Path(DEFAULT_GENUS_BIN)
    if p.exists():
        return p

    which = subprocess.run(
        ["bash", "-lc", "command -v genus || true"],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        universal_newlines=True,
        check=False,
    )
    candidate = which.stdout.strip()
    if candidate:
        return Path(candidate).resolve()

    raise SystemExit("Could not find genus executable. Pass --genus explicitly.")


def derive_outdir(builddir, explicit_outdir=None):
    if explicit_outdir:
        return Path(explicit_outdir).expanduser().resolve()

    name = builddir.name
    if name.startswith("build_prep"):
        mapped = name.replace("build_prep", "build_netlist", 1)
    elif "prep" in name:
        mapped = name.replace("prep", "netlist", 1)
    else:
        mapped = "build_netlist_{0}".format(name)
    return (builddir.parent / mapped).resolve()


def write_tcl(tcl_path, top, outdir, filelist, sdc, liberty):
    txt = ""
    txt += 'set TOP "{0}"\n'.format(top)
    txt += 'set OUTDIR "{0}"\n'.format(outdir)
    txt += 'set FILELIST "{0}"\n'.format(filelist)
    txt += 'set LIBERTY "{0}"\n'.format(liberty)
    if sdc:
        txt += 'set SDC "{0}"\n'.format(sdc)
    else:
        txt += 'set SDC ""\n'
    txt += "\n"
    txt += "file mkdir $OUTDIR\n"
    txt += "file mkdir $OUTDIR/reports\n"
    txt += "file mkdir $OUTDIR/results\n"
    txt += "\n"
    txt += "set_db init_lib_search_path [list [file dirname $LIBERTY]]\n"
    txt += "set_db library [list $LIBERTY]\n"
    txt += "set_db init_hdl_search_path [list [file dirname $FILELIST] [file join [file dirname $FILELIST] rtl]]\n"
    txt += "set_db hdl_language sv\n"
    txt += "set_db information_level 7\n"
    txt += "set_db hdl_append_generic_ports 0\n"
    txt += "set_db hdl_resolve_parameterized_instance_with_structural_module true\n"
    txt += "catch {set_db hdl_track_filename_row_col true}\n"
    txt += "\n"
    txt += 'puts "TOP      = $TOP"\n'
    txt += 'puts "OUTDIR   = $OUTDIR"\n'
    txt += 'puts "FILELIST = $FILELIST"\n'
    txt += 'puts "LIBERTY  = $LIBERTY"\n'
    txt += 'puts "SDC      = $SDC"\n'
    txt += "\n"
    txt += "read_hdl -sv -f $FILELIST\n"
    txt += "elaborate $TOP\n"
    txt += "check_design -unresolved > $OUTDIR/reports/check_unresolved_pre_sdc.rpt\n"
    txt += "\n"
    txt += 'if {$SDC ne "" && [file exists $SDC]} {\n'
    txt += "    read_sdc $SDC\n"
    txt += "} else {\n"
    txt += '    puts "WARNING: continuing without external constraints"\n'
    txt += "}\n"
    txt += "\n"
    txt += "set_db syn_generic_effort medium\n"
    txt += "\n"
    txt += "syn_generic\n"
    txt += "\n"
    txt += "report_qor > $OUTDIR/reports/qor_generic.rpt\n"
    txt += "report_area > $OUTDIR/reports/area_generic.rpt\n"
    txt += "report_timing -max_paths 20 > $OUTDIR/reports/timing_generic.rpt\n"
    txt += "report_power > $OUTDIR/reports/power_generic.rpt\n"
    txt += "report_gates > $OUTDIR/reports/gates_generic.rpt\n"
    txt += "check_design > $OUTDIR/reports/check_design_post_generic.rpt\n"
    txt += "report_messages > $OUTDIR/reports/messages_generic.rpt\n"
    txt += "\n"
    txt += "write_hdl > $OUTDIR/results/${TOP}_generic.v\n"
    txt += "write_sdc > $OUTDIR/results/${TOP}_generic.sdc\n"
    txt += "write_db -common $OUTDIR/results/${TOP}_generic\n"
    txt += "\n"
    txt += 'puts "Genus generic netlist run complete."\n'
    txt += "exit\n"

    tcl_path.write_text(txt, encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(
        description="Run universal Genus generic netlist generation from a prepared RTL build."
    )
    parser.add_argument("--builddir", default=None, help="Prepared RTL directory produced by the prep flow")
    parser.add_argument("--top", default=None)
    parser.add_argument("--sdc", default=None)
    parser.add_argument("--liberty", default=None, help="Liberty file; defaults to a sky130_fd_sc_hd library under {0}".format(DEFAULT_PDK_ROOT))
    parser.add_argument("--genus", default=None)
    parser.add_argument(
        "--outdir",
        default=None,
        help="Output directory for generic netlist and reports; defaults to builddir name with prep->netlist",
    )
    args = parser.parse_args()

    src_builddir = find_prepared_builddir(args.builddir)
    top = choose_top(src_builddir, args.top)
    filelist = src_builddir / "filelist_genus.f"
    sdc = find_sdc(src_builddir, args.sdc)
    liberty = find_liberty(args.liberty)
    genus = find_genus(args.genus)
    outdir = derive_outdir(src_builddir, args.outdir)

    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / "reports").mkdir(parents=True, exist_ok=True)
    (outdir / "results").mkdir(parents=True, exist_ok=True)

    tcl_path = outdir / "run_genus_netlist.tcl"
    wrapper_log = outdir / "run_wrapper.log"
    genus_log = outdir / "genus.log"

    write_tcl(tcl_path, top, outdir, filelist, sdc, liberty)

    genus_dir = str(genus.parent)
    bash_cmd = "\n".join([
        "set -euo pipefail",
        'export PATH="{0}:$PATH"'.format(genus_dir),
        'export CDS_LIC_FILE="{0}"'.format(DEFAULT_CDS_LIC_FILE),
        'export LM_LICENSE_FILE="{0}"'.format(DEFAULT_LM_LICENSE_FILE),
        'echo "PATH=$PATH"',
        'echo "CDS_LIC_FILE=${CDS_LIC_FILE-}"',
        'echo "LM_LICENSE_FILE=${LM_LICENSE_FILE-}"',
        'echo "GENUS_LAUNCH_DIR=$(pwd)"',
        "which genus || true",
        'genus -files "{0}"'.format(tcl_path),
    ])

    run_bash(bash_cmd, logfile=wrapper_log, cwd=outdir)


if __name__ == "__main__":
    main()
