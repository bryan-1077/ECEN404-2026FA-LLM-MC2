# Setup timing closure: passed

Setup timing passed: WNS 0.015 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.015
TNS: None
Violating paths: None
Worst category: unknown
Worst path: open_row_reg[0][0]/Q -> u_request_queue_entries_q_reg[1][wdata][10]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.071 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `rsp_rdata_q_reg[20]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22o_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. unknown (Investigate)
Slack: 0.015 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][wdata][10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.058 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][row][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.066 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][wdata][30]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.066 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][wdata][26]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.068 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][is_write]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.069 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][row][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.07 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][wdata][6]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.071 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][col][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.072 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][bank][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__a31o_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nor2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: All eligible presets (1-3) have zero DRC/antenna and meet setup at the target period (best WNS among them is attempt 3 with setup WNS ≈ +0.067 ns). However, all three have negative hold slack (hold WNS < 0), meaning none are currently successful. Attempt 1 has the tightest hold violation (hold WNS ≈ -0.027 ns; also shows the specific violated paths are around -0.024 to -0.027 ns), whereas attempt 2 and attempt 3 have larger negative hold WNS (≈ -0.039 ns and ≈ -0.020 ns respectively). Given the hold violations are all on short early paths and can be corrected via hold-recovery along setup/clock-path related delay adjustments, the smallest-magnitude hold deficit is the most recoverable choice. For other tradeoffs: attempt 3 has better setup slack (+0.067 vs +0.016 for attempt 1), but it also shows worse hold recovery margin than attempt 1 when judged by hold WNS magnitude (attempt 3: -0.020 ns vs attempt 1: -0.027 ns). Area/power are within limits for all and are not the deciding factor.

Attempt 1 (preset): hold_violated; WNS 0.016; measurements {'die_area_mm2': 0.08905416, 'total_power_w': 0.02340606, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.01; measurements {'die_area_mm2': 0.096567616, 'total_power_w': 0.02348383, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.067; measurements {'die_area_mm2': 0.1055662464, 'total_power_w': 0.02370746, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.015; measurements {'die_area_mm2': 0.08905416, 'total_power_w': 0.02347024, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected checkpoint: attempt 1 (build_GDSII_sa745845_240MHz_01) as the best measured eligible source to repair. Measured results at the target period (4.1667 ns): setup WNS = +0.016 ns (passes), but hold WNS = -0.027 ns (violated). Geometry check shows no DRC violations; die area is 0.089 mm^2 and total postroute power is 0.0234 W, well under the hard limits.

Hold failure evidence (earliest/short paths): hold_postroute.rpt shows multiple violated hold paths all ending at u_request_queue_entries_q_reg[*][wdata][*]/D with very small required time (~0.123–0.127 ns) and arrival time ~0.098–0.101 ns, producing slack around -0.024 to -0.027 ns. In each case the only combinational element in the path is an a22o gate instance named g109069__1617 (and similar g109162__6131, g109044__5122, g109116__1666, etc.) between txn_wdata[*] and the destination D. Specifically, Path 1: g109069__1617 (sky130_fd_sc_hd__a22o_1) contributes 0.100 ns of delay; Path 2: g109162__6131 (sky130_fd_sc_hd__a22o_1) contributes 0.098 ns; Path 3: g109044__5122 contributes 0.101 ns. This pattern indicates negative hold is dominated by too-small early path delay at these sinks, which should be fixable by adding small delay at the end of the data path.

Resize-based repair attempt is preferable to avoid broad fanout buffering: the resize_choices list contains g109069__1617 with from_cell sky130_fd_sc_hd__a22o_1 and allowed replacements to sky130_fd_sc_hd__a22o_2 or sky130_fd_sc_hd__a22o_4. Upsizing an early-path gate generally increases effective delay and capacitance, which should improve early hold slack while minimally impacting overall setup (setup currently has positive but limited margin: the tightest reported setup slack is +0.016 ns on u_request_queue_entries_q_reg[1][wdata][10]/D).

Therefore the smallest-evidence, lowest-disruption experiment is to resize only one representative failing gate instance on the worst (most negative) hold path, starting with the smallest step (a22o_1 -> a22o_2) to recover hold without risking setup regression across the many other near-threshold setup paths. Power/area are expected to remain far under limits given the very small design footprint, but will be re-measured after execution.
