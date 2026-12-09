# Setup timing closure: passed

Setup timing passed: WNS 0.155 ns at 4.348 ns.

Run: `target_230MHz`

# Timing Closure Recommendation Report

Target: 4.348 ns (230.000 MHz)
WNS: 0.155
TNS: None
Violating paths: None
Worst category: unknown
Worst path: u_request_queue_valid_q_reg[0]/Q -> service_wdata_q_reg[25]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.155 ns
Path group: clk
Startpoint: `u_request_queue_valid_q_reg[0]/Q`
Endpoint: `service_wdata_q_reg[25]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.262 ns
Path group: clk
Startpoint: `u_request_queue_valid_q_reg[0]/Q`
Endpoint: `service_wdata_q_reg[4]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.268 ns
Path group: clk
Startpoint: `u_request_queue_valid_q_reg[0]/Q`
Endpoint: `service_wdata_q_reg[12]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.272 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[8]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. unknown (Investigate)
Slack: 0.274 ns
Path group: clk
Startpoint: `u_request_queue_valid_q_reg[0]/Q`
Endpoint: `service_wdata_q_reg[31]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.288 ns
Path group: clk
Startpoint: `u_request_queue_valid_q_reg[0]/Q`
Endpoint: `service_wdata_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.288 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[19]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. unknown (Investigate)
Slack: 0.29 ns
Path group: clk
Startpoint: `u_request_queue_valid_q_reg[0]/Q`
Endpoint: `service_wdata_q_reg[30]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.293 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[29]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.295 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[2]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected preset 2. It has the best (highest) setup slack among the eligible attempts: setup WNS=+0.162 ns (vs +0.112 ns for attempt 1 and +0.034 ns for attempt 3). All attempts have DRC=0 and antenna violations=0, but hold is violated for all. Attempt 2’s hold is slightly worse than attempt 1 in worst slack (hold WNS=-0.042 ns vs -0.035 ns) yet it provides substantially more setup margin, making it a better starting checkpoint for recovery work. Attempt 3 has relatively near-zero hold slack (hold WNS=-0.002 ns) but its setup WNS is much lower (+0.034 ns), so it is less preferable because the priority is passing setup rather than optimizing hold only. Area/power remain within limits for all.

Attempt 1 (preset): hold_violated; WNS 0.112; measurements {'die_area_mm2': 0.0538147376, 'total_power_w': 0.01247814, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.162; measurements {'die_area_mm2': 0.0582446112, 'total_power_w': 0.01248075, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.034; measurements {'die_area_mm2': 0.063539064, 'total_power_w': 0.01270279, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): hold_violated; WNS 0.155; measurements {'die_area_mm2': 0.0582446112, 'total_power_w': 0.01252772, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair build: attempt 2 (build_GDSII_sa742593_230MHz_02).

Measured status at this checkpoint: setup passes with WNS = +0.162 ns at the critical setup paths to service_wdata_q_reg[*] (e.g., service_wdata_q_reg[25] D slack +0.162 ns). Geometry check shows 0 DRC violations. Power and die area are far below hard limits at this point (die_area 0.0582446 mm^2, total power 0.01248075 W).

Measured hold failure at this checkpoint: hold WNS = -0.042 ns (violated). The worst hold paths are all extremely local: for multiple u_request_queue_entries_reg[0][wdata][*]/D pins, the data launched by txn_wdata[*] arrives about 0.100 ns while the required time is 0.142 ns, giving ~-0.042 ns slack. In the shown path decomposition for the worst offenders (e.g., wdata[10], wdata[13]), there is exactly one combinational gate stage contributing ~0.100 ns (cell g76112__5115, g76117__6161, all with cell type sky130_fd_sc_hd__a22o_1) and then immediately the destination D pin (u_request_queue_entries_reg[0][wdata][*]/D is sky130_fd_sc_hd__dfxtp_1). This indicates the hold problem is dominated by insufficient intrinsic/arc delay in these a22o_1 instances feeding the u_request_queue_entries_reg D pins.

Repair strategy chosen (small/evidence-based): insert additional non-inverting delay at the sequential data sinks (u_request_queue_entries_reg D pins) using legal buffer insertions on eligible pins listed in buffer_choices, without touching clock/reset. This targets hold by increasing the early arrival time at the destination D while typically preserving setup margins (setup slack is currently positive across the top reported setup paths).

Because buffer_choices are only provided for u_request_queue_entries_reg[0][*]/D pins where the from_cell is sky130_fd_sc_hd__dfxtp_1, I will start with one sink pin corresponding to a worst hold path (wdata[10]) to verify hold improvement with minimal disruption (single-pin experiment).

Attempt 5 (ai_resize): passed; WNS 0.155; measurements {'die_area_mm2': 0.0582446112, 'total_power_w': 0.01095118, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair attempt/build: attempt 4 (build_GDSII_sa742593_230MHz_ai_62066449_01) as the only available source checkpoint. Geometry evidence: ddr4_controller_top.geom.rpt reports 0 DRC violations.

Measured timing at the current source checkpoint: setup passes with large positive slack on the critical service_wdata_q_reg[*] paths (e.g., +0.155 ns on service_wdata_q_reg[25]/D, +0.262 ns on service_wdata_q_reg[4]/D), so we should preserve this margin.

Measured hold failure: hold WNS is -0.0 ns (a failure), with a violated hold path where the slack is -0.000 ns. The worst/explicitly violated endpoint in hold_postroute.rpt is u_request_queue_entries_reg[0][wdata][15]/D (txn_wdata[15] -> D): required time 0.104 ns, arrival time 0.104 ns, slack -0.000 ns. Several other near-critical hold endpoints are around -0.002 to +0.005 ns.

Corrective approach: insert a small non-inverting delay element at an eligible sequential sink D pin corresponding to the violated hold endpoint, using only pins/cells available in the current buffer_choices. This directly increases early arrival at the D without modifying clock/reset and without changing Boolean function.

Correction to the previous (rejected) plan: u_request_queue_entries_reg[0][wdata][10]/D is not present in the current buffer_choices, so it cannot be used. Instead, the action targets u_request_queue_entries_reg[0][wdata][15]/D, which is explicitly listed as eligible and matches the violated hold endpoint in hold_postroute.rpt.
