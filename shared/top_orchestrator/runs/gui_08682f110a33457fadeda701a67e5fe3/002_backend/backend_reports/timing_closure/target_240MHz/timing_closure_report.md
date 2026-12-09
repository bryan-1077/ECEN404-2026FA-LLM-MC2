# Setup timing closure: passed

Setup timing passed: WNS 0.000 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.0
TNS: None
Violating paths: None
Worst category: unknown
Worst path: u_request_queue_entries_q_reg[1][bank][1]/Q -> u_request_queue_entries_q_reg[2][wdata][27]/D

## Ranked Recommendations

### 1. counter/adduction tree (RTL advisory)
Slack: 0.002 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_tFAW_tracker_act_count_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- For $countones/popcount logic, consider incremental counting, a balanced registered reduction tree, or precomputed partial counts.
- Treat any change as a reviewed RTL proposal because it may alter state update timing.
Human review required for: pipeline insertion, response latency changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.023 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `bank_mem_reg[2][5][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_4, sky130_fd_sc_hd__and2b_1, sky130_fd_sc_hd__buf_12, sky130_fd_sc_hd__probe_p_8, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_2, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__o2bb2ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. counter/adduction tree (RTL advisory)
Slack: 0.026 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_tFAW_tracker_act_count_reg[0]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- For $countones/popcount logic, consider incremental counting, a balanced registered reduction tree, or precomputed partial counts.
- Treat any change as a reviewed RTL proposal because it may alter state update timing.
Human review required for: pipeline insertion, response latency changes

### 4. unknown (Investigate)
Slack: 0.02 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][29]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.025 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][22]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.028 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][30]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.028 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][21]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.028 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][22]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.028 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][9]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.0 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][27]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__o22ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 3: Selected attempt 3. All three presets have 0 DRC/antenna violations but none pass hold at 4.1667ns (negative hold WNS: attempt1 -0.055ns, attempt2 -0.065ns, attempt3 -0.010ns). Attempt 3 has by far the best (closest-to-zero) hold slack among the eligible options, making it the most recoverable for fixing hold. It also has the best setup WNS among the three (attempt1 -0.085ns, attempt2 -0.019ns, attempt3 -0.004ns), so it is least likely to worsen setup while repairing hold. Area and power are within limits for all, with attempt 3 still comfortably under the max constraints and similar headroom to others, so no major tradeoff there.

Attempt 1 (preset): hold_violated; WNS -0.085; measurements {'die_area_mm2': 0.153512856, 'total_power_w': 0.04065819, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS -0.019; measurements {'die_area_mm2': 0.1666654704, 'total_power_w': 0.04057977, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.004; measurements {'die_area_mm2': 0.1824975296, 'total_power_w': 0.04113298, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.0; measurements {'die_area_mm2': 0.1824975296, 'total_power_w': 0.04116111, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source: attempt 3 / build_GDSII_sa742859_240MHz_03 (best measured checkpoint to fix now).

Measured status at this source:
Setup WNS = -0.004 ns (violated). The worst reported setup path (Path 1) is a long combinational chain from u_request_queue_entries_q_reg[1][bank][1]/Q to u_tFAW_tracker_act_count_reg[1]/D. Along this path, the largest single cells/segments in the shown breakdown include sky130_fd_sc_hd__nor2_2 (g101285__6260, delay 0.334 ns), sky130_fd_sc_hd__nand3_2 (FE_RC_65_0, delay 0.193 ns), sky130_fd_sc_hd__nand3_1 (g101231__9315, delay 0.190 ns), and sky130_fd_sc_hd__a21oi_2 (g101198__2398, delay 0.101 ns), plus the earlier dfxtp/dfxbp launch cell sky130_fd_sc_hd__dfxbp_1 (0.406 ns).

Hold WNS = -0.01 ns (violated). The worst hold paths (hold_postroute Path 1-4, etc.) are extremely short: they essentially include txn_wdata[*] then a single combinational cell g1851**__**** = sky130_fd_sc_hd__a22o_1 (delay ~0.100–0.103 ns) and then the destination register u_request_queue_entries_q_reg[...] /D with sky130_fd_sc_hd__dfxtp_1 (0 delay shown). Hold slacks are negative around -0.010 ns to -0.003 ns. Geometry evidence from the source build: geometry report shows no DRC violations, die area is 0.1824975296 mm^2 and total power is 0.04113298 W (both comfortably inside the stated hard limits; however, any timing fixes must preserve these limits in the post-fix measurement).

Repair approach:
Because the hold violations are dominated by the local a22o_1 stage feeding the D pins of u_request_queue_entries_q_reg[*]/D, the most direct legal way (without buffering clock/reset) to increase hold margin is to add delay at those sequential sinks using non-inverting buffers inserted on the data pins. This will push the data arrival later for the hold check while generally having a smaller risk of degrading setup than aggressive upsizing along the long setup-critical path.

No resize action is selected yet because the provided setup critical path involves many logic stages and the resize choices are limited to specific instances listed in resize_choices; additionally, the hold-critical logic is the a22o_1 instances g185159__2398, g185116__7098, g185157__6417, g185161__6260, etc., but those are not present in the resize_choices allowlist. Therefore, hold repair should use buffer insertion, which is supported and targets the actual violating sinks.

Power/area consideration:
Current measured power (0.04113298 W) and die area (0.1825 mm^2) are far below the hard limits (2 W and 4 mm^2), so adding a small number of buffers is expected to remain within limits, but it must be re-measured after execution.

Chosen minimal experiment:
Insert non-inverting buffers on the D pins of the u_request_queue_entries_q_reg instances corresponding to the worst hold paths. These are the endpoints explicitly reported in hold_postroute.rpt (Paths 1-4 show the most negative slack: -0.010 ns to -0.007 ns). Targeting these few endpoints should address the most critical hold failures with minimal additional delay elsewhere.
