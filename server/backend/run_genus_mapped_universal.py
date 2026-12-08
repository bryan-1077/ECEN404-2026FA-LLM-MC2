#!/usr/bin/env python3
import argparse
import subprocess
import sys
from pathlib import Path

DEFAULT_GENUS_BIN = "/opt/coe/cadence/DDI231/bin/genus"
DEFAULT_CDS_LIC_FILE = "5280@coe-vtls2.engr.tamu.edu"
DEFAULT_LM_LICENSE_FILE = "5280@coe-vtls2.engr.tamu.edu"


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


def unique_paths(paths):
    seen = set()
    out = []
    for path_obj in paths:
        resolved = Path(path_obj).expanduser().resolve()
        key = str(resolved)
        if key not in seen:
            seen.add(key)
            out.append(resolved)
    return out


def find_db_candidates(netlistdir):
    results = netlistdir / "results"
    if not results.is_dir():
        return []
    return [p for p in results.rglob("*.db") if p.is_file()]


def validate_netlistdir(netlistdir):
    d = Path(netlistdir).expanduser().resolve()
    if not d.is_dir():
        raise SystemExit("Generic netlist directory not found: {0}".format(d))
    if not (d / "results").is_dir():
        raise SystemExit("Missing results directory in: {0}".format(d))
    if not find_db_candidates(d):
        raise SystemExit(
            "Could not find a generic Genus DB (*.db) under {0}/results. "
            "Run run_genus_netlist_universal.py first and make sure write_db succeeded.".format(d)
        )
    return d


def find_netlist_builddir(explicit_netlistdir=None):
    if explicit_netlistdir:
        return validate_netlistdir(explicit_netlistdir)

    cwd = Path.cwd().resolve()
    if (cwd / "results").is_dir() and find_db_candidates(cwd):
        return cwd

    candidates = []
    for cand in sorted(cwd.iterdir()):
        if cand.is_dir() and cand.name.startswith("build_netlist"):
            if find_db_candidates(cand):
                candidates.append(cand.resolve())

    if not candidates:
        raise SystemExit(
            "Could not auto-find a generic netlist directory. "
            "Run this from a build_netlist* directory or pass --netlistdir."
        )

    preferred = [cand for cand in candidates if cand.name == "build_netlist_mc_lang"]
    if len(preferred) == 1:
        return preferred[0]
    if len(candidates) == 1:
        return candidates[0]

    names = "\n  - ".join(str(c) for c in candidates)
    raise SystemExit(
        "Found multiple generic netlist directories. Pass --netlistdir explicitly:\n  - {0}".format(names)
    )


def score_db_candidate(path_obj, explicit_top=None):
    text = str(path_obj).lower()
    name = path_obj.name.lower()
    score = 0
    if "/syn/" in text:
        score += 40
    if "generic" in text:
        score += 30
    if "mapped" in text:
        score -= 40
    if "memorycontroller" in name or "memory_controller" in name:
        score += 5
    if explicit_top and explicit_top.lower() in text:
        score += 100
    return score


def find_generic_db(netlistdir, explicit_db=None, explicit_top=None):
    if explicit_db:
        p = Path(explicit_db).expanduser().resolve()
        if not p.exists():
            raise SystemExit("Generic Genus DB not found: {0}".format(p))
        if p.suffix.lower() != ".db":
            raise SystemExit("Generic Genus DB must end in .db: {0}".format(p))
        return p

    candidates = unique_paths(find_db_candidates(netlistdir))
    if not candidates:
        raise SystemExit(
            "Could not find a generic Genus DB (*.db) under {0}/results".format(netlistdir)
        )

    ranked = sorted(
        candidates,
        key=lambda p: (
            score_db_candidate(p, explicit_top),
            p.stat().st_mtime,
            str(p),
        ),
        reverse=True,
    )
    return ranked[0]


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


def strip_known_suffixes(name):
    changed = True
    while changed and name:
        changed = False
        for suffix in ("_generic", "_mapped", "_netlist", "_synth"):
            if name.endswith(suffix):
                name = name[: -len(suffix)]
                changed = True
                break
    return name


def choose_top(db_path, explicit_top=None):
    if explicit_top:
        return explicit_top

    parent = db_path.parent
    if parent.name == "syn" and parent.parent.name:
        inferred = strip_known_suffixes(parent.parent.name)
        if inferred:
            return inferred

    return strip_known_suffixes(db_path.stem)


def derive_outdir(netlistdir, explicit_outdir=None):
    if explicit_outdir:
        return Path(explicit_outdir).expanduser().resolve()

    name = netlistdir.name
    if name.startswith("build_netlist"):
        mapped = name.replace("build_netlist", "build_mapped", 1)
    elif "netlist" in name:
        mapped = name.replace("netlist", "mapped", 1)
    else:
        mapped = "build_mapped_{0}".format(name)
    return (netlistdir.parent / mapped).resolve()


def write_tcl(tcl_path, top, outdir, db_path, map_effort, opt_effort):
    txt = ""
    txt += 'set TOP "{0}"\n'.format(top)
    txt += 'set OUTDIR "{0}"\n'.format(outdir)
    txt += 'set DBPATH "{0}"\n'.format(db_path)
    txt += "\n"
    txt += "file mkdir $OUTDIR\n"
    txt += "file mkdir $OUTDIR/reports\n"
    txt += "file mkdir $OUTDIR/results\n"
    txt += "\n"
    txt += 'puts "TOP    = $TOP"\n'
    txt += 'puts "OUTDIR = $OUTDIR"\n'
    txt += 'puts "DBPATH = $DBPATH"\n'
    txt += "\n"
    txt += "read_db $DBPATH\n"
    txt += "\n"
    txt += 'puts "Disabling scan-capable sequential cells for non-DFT mapping"\n'
    txt += "set_db / .use_scan_seqs_for_non_dft false\n"
    txt += "\n"
    txt += "set_db syn_map_effort {0}\n".format(map_effort)
    txt += "set_db syn_opt_effort {0}\n".format(opt_effort)
    txt += "\n"
    txt += "syn_map\n"
    txt += "syn_opt\n"
    txt += "\n"
    txt += "report_qor > $OUTDIR/reports/qor_mapped.rpt\n"
    txt += "report_area > $OUTDIR/reports/area_mapped.rpt\n"
    txt += "report_timing -max_paths 20 > $OUTDIR/reports/timing_mapped.rpt\n"
    txt += "report_power > $OUTDIR/reports/power_mapped.rpt\n"
    txt += "report_gates > $OUTDIR/reports/gates_mapped.rpt\n"
    txt += "check_design > $OUTDIR/reports/check_design_post_mapped.rpt\n"
    txt += "report_messages > $OUTDIR/reports/messages_mapped.rpt\n"
    txt += "\n"
    txt += "write_hdl > $OUTDIR/results/${TOP}_mapped.v\n"
    txt += "write_sdc > $OUTDIR/results/${TOP}_mapped.sdc\n"
    txt += "write_db $OUTDIR/results/${TOP}_mapped.db\n"
    txt += "\n"
    txt += 'puts "Genus mapped netlist run complete."\n'
    txt += "exit\n"

    tcl_path.parent.mkdir(parents=True, exist_ok=True)
    tcl_path.write_text(txt, encoding="utf-8")


def write_summary(summary_path, netlistdir, outdir, genus, db_path, top, tcl_path, setup_only):
    summary = (
        "Generic dir : {0}\n"
        "Out dir     : {1}\n"
        "Genus bin   : {2}\n"
        "CDS_LIC_FILE: {3}\n"
        "LM_LICENSE_FILE: {4}\n"
        "Input DB    : {5}\n"
        "Top         : {6}\n"
        "Tcl         : {7}\n"
        "Setup only  : {8}\n"
    ).format(
        netlistdir,
        outdir,
        genus,
        DEFAULT_CDS_LIC_FILE,
        DEFAULT_LM_LICENSE_FILE,
        db_path,
        top,
        tcl_path,
        setup_only,
    )
    summary_path.write_text(summary, encoding="utf-8")
    print(summary)


def main():
    parser = argparse.ArgumentParser(
        description="Run universal Cadence Genus mapped synthesis from a generic Genus DB."
    )
    parser.add_argument(
        "--netlistdir",
        default=None,
        help="Generic netlist directory produced by run_genus_netlist_universal.py.",
    )
    parser.add_argument("--db", default=None, help="Explicit generic Genus .db file to map.")
    parser.add_argument("--top", default=None, help="Top module name override.")
    parser.add_argument("--genus", default=None, help="Path to the Genus executable.")
    parser.add_argument(
        "--outdir",
        default=None,
        help="Output directory; defaults to build_netlist* renamed to build_mapped*.",
    )
    parser.add_argument("--map-effort", default="medium", choices=["low", "medium", "high"])
    parser.add_argument("--opt-effort", default="medium", choices=["low", "medium", "high"])
    parser.add_argument(
        "--setup-only",
        action="store_true",
        help="Generate run_genus_mapped.tcl and setup_summary.txt without launching Genus.",
    )
    args = parser.parse_args()

    netlistdir = find_netlist_builddir(args.netlistdir)
    db_path = find_generic_db(netlistdir, args.db, args.top)
    top = choose_top(db_path, args.top)
    outdir = derive_outdir(netlistdir, args.outdir)

    try:
        genus = find_genus(args.genus)
    except SystemExit:
        if not args.setup_only:
            raise
        genus = (
            Path(args.genus).expanduser().resolve()
            if args.genus
            else Path(DEFAULT_GENUS_BIN)
        )

    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / "reports").mkdir(parents=True, exist_ok=True)
    (outdir / "results").mkdir(parents=True, exist_ok=True)

    tcl_path = outdir / "run_genus_mapped.tcl"
    wrapper_log = outdir / "run_wrapper.log"
    genus_log = outdir / "genus.log"

    write_tcl(tcl_path, top, outdir, db_path, args.map_effort, args.opt_effort)
    write_summary(
        outdir / "setup_summary.txt",
        netlistdir,
        outdir,
        genus,
        db_path,
        top,
        tcl_path,
        args.setup_only,
    )

    if args.setup_only:
        print("Generated Genus mapped setup only. No run launched.")
        return 0

    genus_dir = str(genus.parent)
    bash_cmd = "\n".join(
        [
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
        ]
    )

    run_bash(bash_cmd, logfile=wrapper_log, cwd=outdir)

    mapped_v = outdir / "results" / "{0}_mapped.v".format(top)
    mapped_sdc = outdir / "results" / "{0}_mapped.sdc".format(top)
    mapped_db = outdir / "results" / "{0}_mapped.db".format(top)
    missing = [p for p in (mapped_v, mapped_sdc, mapped_db) if not p.exists()]
    if missing:
        raise RuntimeError(
            "Genus completed but expected mapped output(s) were not found: {0}. "
            "See logs: {1} and {2}".format(
                ", ".join(str(p) for p in missing),
                wrapper_log,
                genus_log,
            )
        )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
