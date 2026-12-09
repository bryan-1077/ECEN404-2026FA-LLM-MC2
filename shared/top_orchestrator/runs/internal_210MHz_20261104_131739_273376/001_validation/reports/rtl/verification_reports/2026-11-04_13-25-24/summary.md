# Verification report

Run: `2026-11-04_13-25-24`

Overall status: **PASS_WITH_GAPS**

| Stage | Status | Report |
| --- | --- | --- |
| agent1 | PASS | [JSON](agent1/report.json) |
| agent2 | PASS | [JSON](agent2/report.json) |
| agent3 | PASS_WITH_GAPS | [JSON](agent3/report.json) |

## Coverage limitations

- agent3: {'timing_rule': 'tCL', 'reason': 'CAS options are profile metadata, not a fixed host response-latency contract.'}
- agent3: {'timing_rule': 'tRC', 'reason': 'Profile value exists but no reviewed command/event pair implements this requirement. Fixed host response latency is not assumed.'}
- agent3: {'timing_rule': 'tREFI', 'reason': 'Profile value exists but no reviewed command/event pair implements this requirement. Fixed host response latency is not assumed.'}
- agent3: {'timing_rule': 'tRFC1', 'reason': 'Profile value exists but no reviewed command/event pair implements this requirement. Fixed host response latency is not assumed.'}
- agent3: {'timing_rule': 'tRAS', 'reason': 'No physical ACT/column/PRE command pair is exposed; this checks the implemented bank timer only.'}
- agent3: {'timing_rule': 'tRCD', 'reason': 'No physical ACT/column/PRE command pair is exposed; this checks the implemented bank timer only.'}
- agent3: {'timing_rule': 'tRP', 'reason': 'No physical ACT/column/PRE command pair is exposed; this checks the implemented bank timer only.'}
- agent3: {'timing_rule': 'tFAW', 'reason': 'Exact legal boundary was not observed; no boundary coverage claimed.'}
- agent3: {'timing_rule': 'tRAS', 'reason': 'Exact legal boundary was not observed; no boundary coverage claimed.'}
- agent3: {'timing_rule': 'tRCD', 'reason': 'Exact legal boundary was not observed; no boundary coverage claimed.'}
- agent3: {'timing_rule': 'tRP', 'reason': 'Exact legal boundary was not observed; no boundary coverage claimed.'}

Each stage report lists its saved logs and evidence under `artifacts`.
Artifact paths are relative to this run folder. The front end can read
`verification_reports/latest.json` for the latest status and `artifact_base`.
