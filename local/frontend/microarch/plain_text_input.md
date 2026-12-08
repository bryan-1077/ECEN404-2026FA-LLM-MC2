# Plain-text entry for the specification flow

From the repository root, start the new interactive route with:

```sh
bash local/frontend/start_flow.sh --specification --from-text \
  --rtl-generator-model protected.gpt-5.6-terra
```

Describe the controller in plain text, using as many lines as needed. Finish with
a line containing only `.`. The tool displays request YAML and asks for confirmation.
Decline to revise the description; Ctrl+C cancels. No model call is made before
confirmation. The explicit RTL-model option selects the alternate generator used
in the successful controller run; omit it to retain the normal generator default.

The sequence is:

```text
User description → confirmed request.yaml → system specification
    → architecture/contracts → semantic review and one optional repair cycle
    → existing RTL generators → structural integration lint and handoff
```

## Example descriptions

The interactive prompt displays these kinds of references. They are text to
adapt, not presets that are automatically added to a request.

**Baseline controller:**

> Build a DDR4-3200 controller with four banks and 32-bit data. Use a compact
> txn_valid/txn_ready interface, a 2-bit bank selector and 4-bit address (upper
> two bits row, lower two bits column). Provide read responses. Use FIFO ordering,
> four waiting entries plus one active request, open-page policy, refresh and
> tRCD/tRAS/tRP/tRRD/tFAW/tREFI/tRFC protection. Use synchronous active-low reset;
> clear memory and outstanding requests.

**Different host interface:**

> Build a four-bank DDR4-3200 controller with 32-bit AXI4-Lite data and 8-bit
> addresses. Handle independent write-address/data channels, byte strobes and
> read/write response backpressure. Allow one outstanding read and one outstanding
> write. Choose and document the memory address mapping.

**Additional timing behavior:**

> Extend a FIFO DDR4-3200 controller with an explicit tWR=12-cycle minimum between
> WRITE and PRE to the same bank, in addition to the normal timing protections.
> Update history only on committed commands. Choose the internal decomposition
> and expose observations for testing the boundary.

The tWR value above is an illustrative requested constraint, not a claim about
the project's timing library or a JEDEC speed grade. AXI and additional timing
features have not been established by the baseline run and need corresponding
verification support. These examples are not new generation/verification evidence.

## How the description is captured

The intake is lossless: the exact description is stored in `description.txt` and
as an entry in the YAML `requirements` list. It adds the design name and category,
not inferred presets or a fixed feature table. The existing system-specification
stage elaborates structured behavior, interfaces, decisions and verification
intent. YAML capture is deterministic; it does not make a separate extraction
call or claim to resolve ambiguity. Unresolved decisions and unsupported behavior
remain subject to the existing validators, semantic review and approval gates.

The default category is `memory_controller`, which retains controller-role
decomposition checks. Use `--design-type generic` for another kind of block and
`--design-name NAME` to select the design/top name (default `ddr4_controller_top`).
The current-controller compatibility preset is not injected: it would silently
force the compact host interface on requests for interfaces such as AXI. State
any compatibility obligations explicitly in your description. No legacy feature,
bank-count or scheduler menu is applied by this intake; downstream compiler/RTL
support still determines what can actually be built.

## Outputs and other input modes

Each accepted request gets a fresh run directory under the ignored
`local/frontend/microarch/builds/text_runs/` tree. Use `--run-dir PATH` for a fresh
explicit location. The tool prints that directory before confirmation. Artifacts
include `description.txt`, `request.yaml`, generated `source/`, architecture
export, `review/`, optional `repair/`, `build/`, downstream output in `frontend.log`,
and command/exit state in `intake_status.json`. Existing run directories are
rejected; legacy config, generated specs, RTL and testbench outputs are not used
as destinations.

Read a UTF-8 description file instead of prompting:

```sh
bash local/frontend/start_flow.sh --specification --from-text \
  --text-file requirements.txt --rtl-generator-model protected.gpt-5.6-terra
```

Use `--yes` to explicitly accept the displayed request without a confirmation
prompt. Without it, EOF is not approval. For intake only, without model calls:

```sh
bash local/frontend/start_flow.sh --specification --from-text --prepare-only
```

`--microarch-only` runs system/architecture generation and exports review material
without RTL or automatic semantic approval. It can be combined with
`--specification-response responses.json` for offline staged replay. Stage replay
is restricted to proposal-only execution, so it cannot unexpectedly continue to
live RTL calls. Resume an approved interrupted build using the existing
`run_flow.py architecture.yaml --spec-approval ... --build-dir ... --resume` route.
The text intake intentionally starts fresh; it does not accept `--cache` or
`--input` as a substitute for describing a new request.

Append `--simulate` to execute the local simulation runner after successful RTL
and lint. Its current profile supports the compact-host FIFO controller; it does
not support arbitrary interfaces such as AXI. Unsupported input causes simulation
to stop, without altering the requested design or claiming verification. Simulation
cannot be combined with proposal/prepare-only execution or disabled lint.

## Legacy behavior and tests

`start_flow.sh` without `--from-text` keeps the existing behavior. In particular,
the default still invokes `configure_from_text.py` and the `expand_spec` route;
`--cache` still selects the existing config/cache route. Existing explicit
YAML/manifest architecture entry points also retain their behavior. New intake
dispatch occurs before legacy logging, leaving the old `flow.log` untouched.


```sh
cd local/frontend
python3 -m unittest test_microarch_text_intake -v
```

Tests cover exact text/YAML round trips, arbitrary interface requirements without
preset insertion, confirmation and revision, isolated outputs, generation/model
and optional simulation dispatch, failure stops, conflicts, legacy shell dispatch,
and a real network-disabled text-to-specification-to-architecture replay using an
unrelated byte-register fixture. No paid calls are needed for these checks.
