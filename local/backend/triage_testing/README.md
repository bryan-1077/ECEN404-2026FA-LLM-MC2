# RTL Triage Testing

This folder contains the original controller and an intentionally faulty variant for testing RTL failure triage. Both archives retain all 11 source files and the `ddr4_controller_top` integration module.

- `MemoryController_legacy.zip`: Byte-for-byte backup of the original project-root archive. This is a baseline, not a certification that the original design is bug-free.
- `MemoryController.zip`: Modified test archive with logic faults and an undefined module instance that causes deterministic prep review to fail.
- `MemoryController_logic_faults.zip`: Preserved previous test archive with only the four logic/design faults, before adding the prep failure.
- `rtl/`: Extracted modified sources for inspection.
- `changes.diff`: Exact changes from the legacy sources.
- `mutations.json`: Fault descriptions and archive SHA-256 checksums.
- `prep_failure_check.json`: Local prep-review comparison showing the previous archive passes and the new archive fails on the missing dependency.
- `run_triage.py`: Calls the existing RTL triage function with the complete source bundle and optional real diagnostic logs.
