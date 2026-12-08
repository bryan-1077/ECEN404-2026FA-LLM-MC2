Agent 4 uses native Yosys/EQY preparation and one SBY `mode prove` strategy.
Both `main()` and the pipeline's `system_main()` call `SystemLECAgent.run()`,
inherited unchanged from `LEC_Agent`.

Ordinary runs require no native rule file or design-specific profile. The
existing flattening, memory mapping, FF consolidation and `clk2fflogic` preserve
internal names for native EQY automatic matching and partitioning. EQY chooses
its normal proof boundaries from the prepared designs. Agent 4 does not hide
names, bind all points, merge partitions automatically, choose state matches,
generate amendments or retry proofs with different boundaries.

`coverage.json` audits every external output bit, every native partition and its
internal premises. Every output bit must be asserted by native EQY, including
constant, alias and gold-X outputs. Internal premises are permitted when they
have supporting producer assertions. PASS requires complete coverage, native
global success, and both strategy and SBY PASS receipts for every emitted
obligation, including supporting partitions. Incomplete or empty receipt sets
cannot pass. Python does not decide equivalence of constants, aliases or state.

An internal partition failure can arise from unreachable combinations of
cutpoints and is INCONCLUSIVE. FAIL requires a completed native counterexample
in a closed cone whose assertions are all external outputs. Agent 4 does not
validate arbitrary internal witnesses against the complete controller. Mixed
internal/output failures can therefore remain INCONCLUSIVE even for real bugs.

Native partitioning retains useful match points and often produces manageable
proofs, but cannot infer every state relationship or guarantee tractable proofs.
rIC3 performs unbounded reachability/invariant reasoning within the selected
resource budget. Timeouts, unresolved cutpoint failures, unsupported models and
native witness-conversion errors remain INCONCLUSIVE with generated designs,
logs and per-partition receipts available.
The flow does not impose a reset, synchronize clocks, initialize state to zero,
or change EQY's original gold-X synthesis don't-care semantics.

Native EQY can automate same-name matching, driver/alias grouping and structural
cone construction. `group`/`join` control grouping; `bind` controls cut boundaries;
`merge`/`sticky` coalesce partitions; `amend` imports gold context. None of these
can infer arbitrary semantic register correspondences or guarantee tractable
proofs. `sat` uses bounded-depth k-induction; SBY `prove` with rIC3 is retained
here for unbounded IC3 proofs. See the
[configuration reference](https://yosyshq.readthedocs.io/projects/eqy/en/latest/config.html)
and [proof strategies](https://yosyshq.readthedocs.io/projects/eqy/en/latest/strategies.html).
The installed EQY does not implement every feature described by newer docs
(notably attribute patterns, `ramend`, and path-based merging); this flow uses only tested native
commands in the installed toolchain.

Supported pairs must have a complete corresponding external interface, a
selected top, and functional models for their implementation cells. Hierarchy
and internal names can differ. Arbitrary external port remapping, FSM encoding
correspondences, missing functionality or environmental constraints cannot be
guessed safely. Such unsupported or unresolved comparisons are INCONCLUSIVE.

The default `--sby-engine auto` selects `aiger rIC3 -e ic3` when `rIC3` is
executable on the tool PATH, otherwise `abc pdr`. Explicit `--sby-engine
'abc pdr'` remains available. Explicit rIC3 selection with no installed rIC3
is INCONCLUSIVE; engine errors never silently switch solvers. The installed
SBY must support its native rIC3 AIGER backend. `depth` does not bound an IC3
proof.

With the validated rIC3 1.5.2/Yosys installation, a purely combinational
counterexample can fail native witness conversion (`non-default initial state
not supported`). Such a run is INCONCLUSIVE with a tool error, even if the solver
reported FAIL. ABC PDR remains a selectable native alternative for that case;
Agent 4 does not repair witnesses or reinterpret solver output as a confirmed
mismatch. Sequential rIC3 counterexamples and combinational ABC counterexamples
are covered by the smoke tests.

For an ordinary comparison:

```bash
source tools/oss-cad-suite/environment
python3 -B server/validation/agent4_lec.py /path/to/rtl \
  --netlist /path/to/mapped.v --library /path/to/cells.lib --top chip
```

Optional native rules can be supplied with
`--eqy-amendments /path/to/rules.eqy` to augment native matching and partitioning.
They are not required for a new build. `settings.partitioning` records
`native_eqy`; the selected configuration and rule paths identify any overrides.
The historical profiles below remain opt-in and unchanged.
The existing option and JSON key retain their names for compatibility. The
file accepts `[match MODULE_PATTERN]` with `gold-match`, and
`[partition MODULE_PATTERN]` with `amend` and `merge`. Each directive accepts
the native one-pattern or two-pattern form; omitting the module pattern uses
EQY's default module scope. Patterns, including wildcards, regular expressions
and backreferences, are passed verbatim to EQY. Agent 4 checks only the section,
directive and argument count; EQY performs matching, merging and verification.
External preparation, strategy, recoding and options sections remain rejected.
Explicit patterns remain opaque; no Python matching or generated assumptions
are added. All native summary obligations must pass. A failed internal cutpoint
proof remains INCONCLUSIVE; FAIL requires a native counterexample in a closed,
observable output cone. Setup, missing proof receipts, timeouts and tool errors
cannot pass.

For settings shared between manual and automated execution, select a JSON file
with `--lec-config FILE`, or set `AGENT4_LEC_CONFIG` in the process that launches
the pipeline. The selected file overrides the corresponding constructor/CLI
values, including defaults explicitly forwarded by older pipeline versions.
`--lec-config` takes precedence over the environment variable. Supported keys
are `sby_engine`, `eqy_amendments`, `depth`, `jobs`, `proof_timeout`, and `timeout`.
Amendment paths in the JSON are relative to that JSON file. Without a profile,
normal CLI/constructor values apply. No profile or amendments are auto-discovered
from the design or build directory.

`proof_timeout` is the native SBY budget for each partition. `timeout` is the
overall EQY wall budget, including preparation and all proof workers. If
`proof_timeout` is omitted it equals `timeout`, preserving previous CLI behavior.
The generated `proof.eqy`, copied settings/amendments and resolved engine/budgets
in `lec_report.json` make each invocation reviewable.

The saved `agent4_configs/validated_65.json` profile preserves the November 9
65-partition benchmark: its three amendments are copied verbatim from
`shared/lec_runs/ric3_full_benchmark_vynbhb4m/ric3_all.eqy`; preparation remains
`prep -flatten`, `hierarchy -simcheck`, `memory_map`, `opt_merge`, `clk2fflogic`,
`opt_clean`, `check -assert`. The profile selects auto (rIC3 on the validated
toolchain), depth 20, 1200 seconds per partition and four workers. Its six-hour
overall budget matches the benchmark allocation rather than imposing a
1200-second limit across preparation and all partitions.

To reproduce that configuration manually with the saved source manifest,
mapped netlist and functional Liberty handoff:

```bash
python3 -B server/validation/agent4_lec.py /path/to/manifest.json \
  --lec-handoff /path/to/lec_handoff.json --sv-frontend slang \
  --lec-config server/validation/agent4_configs/validated_65.json
```

For the existing full pipeline, set the profile before your normal invocation:

```bash
export AGENT4_LEC_CONFIG="$PWD/server/validation/agent4_configs/validated_65.json"
python3 -B server/validation/run_pipeline.py /path/to/manifest.json \
  --system --lec-handoff /path/to/lec_handoff.json --lec-sv-frontend slang
```

The unchanged orchestrator otherwise explicitly selects ABC PDR and a
600-second overall timeout. Use an Agent 4 profile to select auto/rIC3 and
appropriate budgets through that entrypoint. To choose ABC while a profile is
active, set `sby_engine` to `abc pdr` in a separate profile, or unset the profile
and use the existing pipeline `--lec-sby-engine 'abc pdr'` flag.

For automatic verification across builds, the shared settings must contain
engine/resource settings only, for example:

```json
{"sby_engine": "auto", "jobs": 4, "proof_timeout": 1200, "timeout": 21600}
```

Set `AGENT4_LEC_CONFIG` to that one reusable settings file before launching the
unchanged pipeline, or select it with `--lec-config` manually. Do not include an
`eqy_amendments` key or select a historical controller profile for a new build.
This does not require a new settings file per build. Agent 4 respects an explicit
engine selection; it does not silently reinterpret the orchestrator's ABC
argument as rIC3. Both entrypoints use identical configuration precedence and
the same native matching and partitioning flow with these settings.

The validated amendments describe that saved design pair; they are external
configuration, not defaults for arbitrary designs. New comparisons use native
EQY automatic matching and partitioning without amendments. Unresolved proofs
remain INCONCLUSIVE; users are not required to construct another amendment file.
Reproducing the benchmark
also requires its exact RTL/netlist/Liberty, frontend and tool versions. Small
smoke tests validate this integration; they do not constitute a new 65/65 run.

The separate `agent4_configs/validated_49_230mhz.json` profile selects the exact
native rules used by allocation 743079's fresh 49/49 rIC3 proof. Its external
rule file adds a counter match, retains `amend cmd_ready`, and merges the
pending/ready producer so both outputs remain asserted. The counter match has
a required producer proof; it does not force equality by name. The profile
selects explicit rIC3, depth 20, four workers, 1200 seconds per partition and a
six-hour overall budget. The saved proof covers all 35 external output bits;
see [full native proof evidence](../../shared/lec_runs/agent4_743079_native_full_nbh_396q/REPORT.md).
The profile is opt-in for that authenticated design pair, not a default for
new controllers. The existing 220 MHz profile is unchanged.

Select the new profile manually with
`--lec-config server/validation/agent4_configs/validated_49_230mhz.json`, or set
`AGENT4_LEC_CONFIG` to its absolute path in the actual process launching Agent 4
through the pipeline. Rule paths resolve relative to the JSON profile, and the
resolved settings and verbatim rule file remain copied into each run's evidence.
No complete controller proof or full pipeline is run by the loader tests.

Run the focused synthetic checks without repository RTL:

```bash
source tools/oss-cad-suite/environment
python3 -B -m unittest discover -s server/validation -p test_agent4_automatic.py -v
python3 -B -m unittest discover -s server/validation -p test_agent4_ric3.py -v
python3 -B -m unittest discover -s server/validation -p test_agent4_eqy_rules.py -v
```
