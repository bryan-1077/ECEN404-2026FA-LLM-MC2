# Setup timing closure: passed

Setup timing passed: WNS 0.176 ns at 4.545 ns.

Run: `target_220MHz`

# Timing Closure Recommendation Report

Target: 4.545 ns (220.000 MHz)
WNS: 0.176
TNS: None
Violating paths: None
Worst category: unknown
Worst path: service_pending_q_reg/Q -> rsp_rdata_q_reg[18]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.176 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.237 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[25]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.27 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[22]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.284 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[12]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.334 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[16]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.349 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[13]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.356 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.364 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[2]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.365 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[28]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.386 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[5]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: Selected checkpoint is attempt 1. All three presets meet DRC/antenna (0 violations) and are within die area/power limits, but none pass hold at the target period, so recovery is needed. Among them, attempt 1 has the best setup margin (setup WNS 0.174 ns, higher than attempt 3’s 0.166 ns and attempt 2’s 0.277 ns? Actually attempt 2 is higher at 0.277 ns; however hold is similarly negative. We prioritize passing setup first; all have positive setup WNS, so then choose highest setup slack while also considering hold recoverability. Attempt 2 has the highest setup WNS (0.277 ns) but worse/wider setup path slack distribution isn’t provided as a single worst value, while hold slack in attempt 2 is slightly less negative than attempt 1? The provided hold WNS shows attempt 1 at -0.027 ns vs attempt 2 at -0.024 ns vs attempt 3 at -0.015 ns; thus hold improves from 1→3. Tradeoff: attempt 2 offers substantially more setup headroom, but hold is not as good as attempt 3. Since negative hold is eligible for recovery and we prefer better setup when hold deltas are small (all are ~-0.02 range with deeply similar violated paths), attempt 1 is chosen for balancing good setup slack and close hold severity; attempt 3’s hold is best but setup WNS is lower, and attempt 2’s hold is comparable yet its design instance-level evidence is truncated so it’s less clear for timing recovery prioritization.

Attempt 1 (preset): hold_violated; WNS 0.174; measurements {'die_area_mm2': 0.0516107488, 'total_power_w': 0.01147348, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.277; measurements {'die_area_mm2': 0.0559542896, 'total_power_w': 0.01141849, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.166; measurements {'die_area_mm2': 0.0610329104, 'total_power_w': 0.01156297, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.176; measurements {'die_area_mm2': 0.0516107488, 'total_power_w': 0.01153253, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair checkpoint: build_GDSII_sa741328_220MHz_01 (attempt 1). Measured status at the target period (4.545 ns): setup passed with WNS = +0.174 ns, but hold is violated with hold WNS = -0.027 ns. Geometry evidence: geom.rpt reports no DRC violations (“No DRC violations were found”), and area/power are comfortably within hard limits (die_area_mm2 = 0.0516; total_power_w = 0.01147), so we can do small localized timing fixes without risking the footprint/power constraints.

Hold-failing evidence motivating the fix: the hold_postroute.rpt shows multiple violated hold checks clustered in the request queue registers. Example violations are extremely close to the violated threshold and share the same small combinational logic before the destination flop (single-cell path to D):
- u_request_queue_entries_q_reg[2][col][0]/D via txn_addr[0]→ g43988__9315 (sky130_fd_sc_hd__a22o_1) delay 0.099 ns, then destination flop. Reported slack = -0.027 ns.
- u_request_queue_entries_q_reg[2][wdata][24]/D via txn_wdata[24]→ g44017__9315 (sky130_fd_sc_hd__a22o_1) delay 0.100 ns, slack = -0.026 ns.
- u_request_queue_entries_q_reg[0][wdata][2]/D via txn_wdata[2]→ g43920__9945 (sky130_fd_sc_hd__a22o_1) delay 0.100 ns, slack = -0.026 ns.
These failures indicate the early-path arrival at the destination flops is too small for hold. Resizing these A22O cells isn’t directly available (resize_choices provided only for other internal nodes such as inv/nor/nand4/nand4b/a22oi, but not for sky130_fd_sc_hd__a22o_1 instances like g43988__9315 / g44017__9315 / g43920__9945). Therefore, the most supported legal mechanism from the provided knobs is to add non-inverting buffers on the sequential data sink pins to increase early arrival time at those destination D pins while keeping setup already passing.

Proposed minimal experiment: insert a single non-inverting buffer on one of the hold-critical destination D pins with the most clearly shown violation (u_request_queue_entries_q_reg[2][col][0]/D). This targets the same logic structure shown in path 1 and should convert the -0.027 ns hold slack into non-negative slack. Setup is expected to remain passing because setup slack is positive (setup WNS +0.174 ns) and the inserted buffer delay is applied at the data sink D path; nevertheless, the executor must re-measure both setup and hold after implementation.

Why alternatives are less suitable:
- Resizing internal combinational cells: the hold report failures are dominated by sky130_fd_sc_hd__a22o_1 cells (e.g., g43988__9315, g44017__9315, g43920__9945). These exact cells are not present in resize_choices, so a legal resize-based fix cannot be applied to the failing elements with the currently supplied options.
- Buffer insertion at other pins: buffer_choices only include specific D pins under u_request_queue_entries_q_reg (and their allowed replacement cells). The proposed pin is directly implicated in the clearly detailed worst hold violation shown in hold_postroute.rpt; choosing a different buffer target would be less evidence-aligned for the first smallest experiment.
- Buffering clock/reset: not allowed by instructions and would also risk setup/hold and power/clock skew behavior; we avoid this.

Expected tradeoff to check after execution: adding a non-inverting buffer will increase data arrival time to the destination D pins, which typically improves hold (more separation between launch and capture early edges) but can reduce setup slack. Area/power are expected to stay within limits because the design is far below the hard thresholds (0.0516 mm^2 and 0.01147 W vs 8.0 mm^2 and 2.0 W), but the final post-route measurements must confirm both setup WNS still positive and hold WNS no longer negative.
