# Setup timing closure: passed

Setup timing passed: WNS 0.623 ns at 4.762 ns.

Run: `target_210MHz`

# Timing Closure Recommendation Report

Target: 4.762 ns (210.000 MHz)
WNS: 0.623
TNS: None
Violating paths: None
Worst category: unknown
Worst path: service_cycles_left_q_reg[0]/Q -> rsp_rdata_q_reg[18]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.623 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.631 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.648 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[4]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.656 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[24]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.656 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.662 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[30]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.665 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.674 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[9]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.705 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[19]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.705 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. All three attempts have zero DRC and antenna violations and are within the provided die area/power limits, but all fail hold (negative hold WNS). Attempt 2 has the best setup headroom (setup WNS +0.624 ns vs +0.200 ns for attempt 1 and +0.458 ns for attempt 3) while having only slightly worse hold than attempt 3: hold WNS is -0.031 ns for attempt 2, compared to -0.038 ns (attempt 1) and -0.011 ns (attempt 3). Between attempts with similar hold failure, attempt 2 is preferred because it has the strongest and most reliable setup slack for the timing resizer to work from; attempt 1 is much weaker on setup, and attempt 3 improves hold but offers less setup margin than attempt 2. None are declared passed; the choice is purely the best checkpoint given the tradeoff among setup strength and hold failure severity/recovery likelihood.

Attempt 1 (preset): hold_violated; WNS 0.2; measurements {'die_area_mm2': 0.0518196992, 'total_power_w': 0.01098782, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.624; measurements {'die_area_mm2': 0.0560625184, 'total_power_w': 0.01088588, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.458; measurements {'die_area_mm2': 0.061146144, 'total_power_w': 0.01116048, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.623; measurements {'die_area_mm2': 0.0560625184, 'total_power_w': 0.01094168, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair checkpoint: build_GDSII_sa739538_210MHz_02 (attempt 2) based on best setup headroom among the measured hold-violating builds, while staying safely within limits (die_area 0.0561 mm^2, total_power 0.0109 W).

Measured status at this checkpoint: setup is passing with WNS (setup) = +0.624 ns (e.g., Path 1 to rsp_rdata_q_reg[18]/D has 0.624 ns slack). Hold is failing with hold WNS = -0.031 ns. The hold report shows repeated, very-short combinational paths into u_request_queue_entries_q_reg[*][wdata][*]/D with slack consistently around -0.030 to -0.031 ns. For example, Path 1: Beginpoint txn_wdata[19] -> g46011__6131 (sky130_fd_sc_hd__a22o_1, delay 0.099) -> u_request_queue_entries_q_reg[3][wdata][19]/D (dfxtp_1) gives arrival time 0.099 vs required 0.131, slack -0.031 ns.

Geometry evidence: ddr4_controller_top.geom.rpt reports no DRC violations found, so the design is legally placed/routed with no identified geometry blockers.

Source of hold violations motivating the action: all top hold violators are in the u_request_queue_entries_q_reg array paths dominated by sky130_fd_sc_hd__a22o_1 instances (e.g., g46011__6131, g45809__6131, g45814__5107, g45939__5107, g45932__4733, etc.) feeding the D pin of dfxtp_1 flops. Because the failing hold is small and negative, the preferred minimal change is to increase effective minimum delay at the sequential sink without relying on global timing changes that could jeopardize setup.

Repair strategy chosen (hold repair, preserve setup): insert non-inverting data buffers at the violated sequential data sinks rather than resizing the upstream logic in the critical setup paths (setup paths shown are dominated by the service_cycles_left_q_reg[0] -> clkbuf_1 -> a221oi_1 / nand4b_1 chain, which already has large positive slack). This reduces risk to setup closure while directly targeting the short hold paths at u_request_queue_entries_q_reg[*][*][*]/D.

Expected tradeoff: buffer insertion increases data arrival time at the registers, which is typically detrimental to setup but beneficial to hold. Since setup at this checkpoint is comfortably positive (WNS +0.624 ns on the shown max paths), a small number of targeted buffers is expected to repair hold while remaining within setup headroom. Area/power impact must be re-checked after execution against the hard limits (die area <= 4 mm^2 and total power <= 2 W).
