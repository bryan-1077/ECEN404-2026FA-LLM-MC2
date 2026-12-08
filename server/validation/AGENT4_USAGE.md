# Agent 4: native RTL-to-netlist equivalence

The simplified `agent4_lec.py` already supports both standalone and pipeline
execution. Both enter `LEC_Agent.run()` and generate the same EQY configuration.
`--system` adds pipeline report aliases; it does not change the proof. No frontend,
backend, RTL, mapped netlist, Liberty library, or orchestrator changes are needed.

## Terminal use

Run from the project root with Yosys, EQY, SBY, and the selected solver available
on PATH. For this checkout's existing tool installation:

```bash
export PATH="$PWD/tools/oss-cad-suite/bin:$PATH"
python3.11 -B server/validation/agent4_lec.py /path/to/rtl/ \
  --netlist /path/to/mapped.v --library /path/to/cells.lib \
  --top my_top --report-root /path/to/reports --timeout 1200 --jobs 4
```

The positional input can instead be one RTL file, several ordered RTL files, or
a JSON manifest containing `top_module` and an ordered `rtl_files` list. Manifest
paths are relative to the manifest directory. Directory discovery recursively
selects `.v` and `.sv` files; use explicit files or a manifest when package/source
order matters, or when a directory also contains testbenches or unrelated RTL.
Selected netlists and libraries are excluded from directory discovery.

Repeat `--netlist`, `--library`, or `--include-dir` as needed. Specify
`--implementation-top mapped_top` when synthesis renamed the top. The default
SystemVerilog frontend selection tries built-in Slang, then the Slang plugin,
then Yosys's Verilog frontend; `--sv-frontend verilog` selects the latter directly.
`--eqy` and `--yosys` accept executable paths. Both designs must have the same
complete external port interface, and top names must be simple HDL identifiers.
Functional `.lib` libraries are required; Verilog library files can be included
in the repeated netlist source inventory. Port remapping is unsupported.

## Pipeline use

The existing `run_pipeline.run_system_pipeline()` calls:

```python
system_main([str(manifest_path), '--system', '--validation-run', run_dir,
             '--lec-handoff', lec_handoff] + lec_options)
```

`system_main()` and the terminal `main()` use the same argument parser and proof
implementation. The handoff selects the current implementation and libraries,
without guessing a build directory. A minimal handoff is:

```json
{
  "implementation": {"top": "my_top", "netlist": "results/mapped.v"},
  "synthesis": {"library_files": ["lib/cells.lib"]}
}
```

Handoff paths are relative to that JSON's directory. `netlist_files` can replace
`netlist` for multiple files. Existing netlist hashes and parameter overrides are
still checked/applied by the existing input adapter.

To invoke only Agent 4 through the existing controller pipeline CLI:

```bash
python3.11 -B server/validation/run_pipeline.py /path/to/manifest.json \
  --lec-only --validation-run /path/to/upstream/run \
  --lec-handoff /path/to/lec_handoff.json --lec-timeout 1200
```

The pipeline's manifest discovery is controller-specific. Agent 4 itself accepts
arbitrary designs through its terminal CLI or `system_main()`. `--validation-run`
records upstream provenance; Agent 4 does not rerun or independently validate
Agents 1–3. The default `--lec-strategy auto` uses the single native SBY strategy.
The old pipeline `sat` option is unsupported by this simplified Agent 4.

Each invocation creates a unique `<report-root>/<run>/agent4` directory, defaulting
to `shared/lec_runs`. It retains `proof.eqy`, `eqy.log`, `eqy_execution.json`,
prepared design JSON, and the entire `eqy_work` tree, including native partition
metadata, solver logs, and available VCD/testbench witnesses. Results are in
`lec_report.json`, `verdict.json`, and run-level summaries. System mode also writes
`system_report.json` and `system_lec_report.json`. Exit code is 0 for PASS and 1
for FAIL or INCONCLUSIVE; JSON distinguishes those two outcomes.

## Preparation correction and saved evidence

The only production change adds `opt_merge` between `memory_map` and
`clk2fflogic`, on both sides. `prep` uses `opt -noff`, leaving duplicate flip-flops
unmerged. Imported Liberty models can create identical flip-flops for the two
polarities of one physical state. Lowering those copies separately gives EQY
separate sampled state and can break internal partition relationships.
Native `opt_merge` consolidates identical cells before that lowering. It does not
add reset assumptions or edit explicit initializers. Native gold-X synthesis
don't-care semantics remain in force. See Yosys's
[opt_merge documentation](https://yosyshq.readthedocs.io/projects/yosys/en/0.43/cmd/opt_merge.html).

Evidence reviewed:

- The saved simplified run
  `shared/lec_runs/manual_agent4/2026-11-03_22-31-09_8psi3_4a/agent4`
  has 8 PASS and 57 FAIL partitions, classified INCONCLUSIVE with no confirmed
  closed external counterexample. Its `gate.log` includes identical Liberty
  flip-flops with separate Q state. Failed partitions' VCDs include arbitrary
  internal inputs; these do not establish a reachable full-design mismatch.
- `shared/lec_matching_20261103_01` records experiments against models from a
  full-pipeline run. That original source-run directory was unreadable here;
  the saved experiment outputs and the accessible simplified run were reviewed.
  Its manifest notes an internal vector width discrepancy;
  the simplified saved run has `req_array_packed` widths of 204 versus 4.
  Removing that match still left 8 PASS and 53 FAIL partitions. Removing internal
  cutpoints and combining the observable outputs timed out after about 617 s.
  Neither experiment establishes full equivalence or a confirmed design bug.
- A tiny dual-output Liberty fixture reproduces the problem without controller
  logic: the original preparation gives `q: PASS`, `qn: FAIL`, hence INCONCLUSIVE.
  Native `opt_merge` reduces six lowered gate FF cells to three and proves both
  partitions. Adding `-keepdc` leaves those uninitialized duplicates unmerged and
  retains the failure, so the correction uses plain native `opt_merge`.

This supports a standard synthesis-preparation correction. It does not establish
that every controller failure has the same cause. Remaining failures may reflect
native internal matching/state correspondence or proof complexity; an actual
design mismatch requires a valid external counterexample. No matching overrides,
clock heuristics, manual partition grouping, reset changes, or controller-specific
logic were added. The full controller proof was not rerun.

## Result interpretation and lightweight validation

PASS requires successful global EQY completion and all listed obligations passing.
FAIL requires native failure with a nonempty non-induction counterexample in a
closed observable output cone. Arbitrary internal cutpoint failures, incomplete
proofs, timeouts, setup-only runs, and preparation/tool errors are INCONCLUSIVE.
Some real mismatches can therefore remain INCONCLUSIVE until EQY proves a closed
external cone. All native evidence remains available for inspection.

The tiny-design checks and their logs are retained under
`shared/lec_runs/agent4_finalization_checks`; `results.json` records reports for
standalone PASS, deliberate mismatch FAIL, multiple RTL files, pipeline entry
points, dual-output Liberty state, explicit initialization mismatch, and setup-only
INCONCLUSIVE. Internal-counterexample and timeout classification guards were also
checked. The existing seven subprocess supervision tests passed. These checks do
not invoke the saved DDR4 controller proof or the older experimental Agent 4
suites, which target the previous larger API.
