# Verification report

Run: `2026-11-11_00-19-49`

Overall status: **PASS_WITH_GAPS**

| Stage | Status | Report |
| --- | --- | --- |
| agent1 | PASS | [JSON](agent1/report.json) |
| agent2 | PASS | [JSON](agent2/report.json) |
| agent3 | PASS_WITH_GAPS | [JSON](agent3/report.json) |

## Coverage limitations

- agent3: {'timing_rule': 'tFAW', 'reason': 'Exact legal boundary was not observed; no boundary coverage claimed.'}

## Informational verification scope

- agent3: {'timing_rule': 'tRAS', 'reason': 'No physical ACT/column/PRE command pair is exposed; this checks the implemented bank timer only.'}
- agent3: {'timing_rule': 'tRCD', 'reason': 'No physical ACT/column/PRE command pair is exposed; this checks the implemented bank timer only.'}
- agent3: {'timing_rule': 'tRP', 'reason': 'No physical ACT/column/PRE command pair is exposed; this checks the implemented bank timer only.'}

## Verified non-applicable requirements

- agent3 / tCCD_L: Physical command/fixed-latency mechanism is outside the verified behavioral host interface and selected specifications.
- agent3 / tCCD_S: Physical command/fixed-latency mechanism is outside the verified behavioral host interface and selected specifications.
- agent3 / tCL: Physical command/fixed-latency mechanism is outside the verified behavioral host interface and selected specifications.
- agent3 / tRC: Physical command/fixed-latency mechanism is outside the verified behavioral host interface and selected specifications.
- agent3 / tRFC1: Physical command/fixed-latency mechanism is outside the verified behavioral host interface and selected specifications.
- agent3 / tRRD: Disabled by authenticated normalized controller configuration.
- agent3 / tWR: Physical command/fixed-latency mechanism is outside the verified behavioral host interface and selected specifications.

Each stage report lists its saved logs and evidence under `artifacts`.
Artifact paths are relative to this run folder. The front end can read
`verification_reports/latest.json` for the latest status and `artifact_base`.
