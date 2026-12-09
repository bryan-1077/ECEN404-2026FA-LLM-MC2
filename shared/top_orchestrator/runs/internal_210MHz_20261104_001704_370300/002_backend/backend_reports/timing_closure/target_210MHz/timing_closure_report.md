# Setup timing closure: passed

Setup timing passed: WNS 0.021 ns at 4.762 ns.

Run: `target_210MHz`

# Timing Closure Recommendation Report

Target: 4.762 ns (210.000 MHz)
WNS: 0.021
TNS: None
Violating paths: None
Worst category: unknown
Worst path: u_request_queue_entries_q_reg[3][bank][1]/Q_N -> u_request_queue_entries_q_reg[3][is_write]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.021 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[3][is_write]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.022 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[3][bank][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.026 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[3][row][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.03 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][28]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.031 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[13]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.034 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[3][bank][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.035 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.035 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[3][col][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.036 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[2][bank][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.036 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][3]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand4_4, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected preset 2. Both eligible attempts have 0 DRC and 0 antenna issues, but neither has passed hold at the target period (negative hold WNS in both cases: attempt 2 hold WNS -0.051 ns; attempt 3 hold WNS -0.032 ns). Attempt 2 has passing setup slack (setup WNS +0.011 ns) while attempt 3 fails setup (setup WNS -0.075 ns). Given the priority to prefer passing setup over failing setup, attempt 2 is more recoverable: its setup is already close to meeting timing, while hold needs repair in both. Attempt 3 is worse because it has both setup violations and hold violations, so there’s less timing headroom to trade during hold recovery. Area/power are within limits for both, with attempt 2 slightly lower than attempt 3, but the dominant differentiator is setup pass vs setup fail.

Attempt 1 (preset): physical_verification_failed; WNS None; measurements {}

Attempt 2 (preset): hold_violated; WNS 0.011; measurements {'die_area_mm2': 0.1672266336, 'total_power_w': 0.03539185, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.075; measurements {'die_area_mm2': 0.183084968, 'total_power_w': 0.03600415, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.021; measurements {'die_area_mm2': 0.1672266336, 'total_power_w': 0.03545367, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source attempt/build: attempt 2 (build_GDSII_sa733567_210MHz_02). Geometry check shows no DRC violations (“No DRC violations were found”). Setup timing passes narrowly at the target period: the worst shown setup slack is +0.011 ns (Path 1 MET setup: required 5.056 ns, arrival 5.045 ns). Post-route hold timing fails for multiple short source-to-dest paths: worst hold slack is about -0.051 ns with very small “other end arrival” (~0.041 ns) and required time 0.149 ns (Path 1 hold: arrival 0.098 ns, slack -0.051 ns; similar -0.050 ns, -0.049 ns across other wdata bit endpoints). The critical failing arcs are extremely close to the registering cell: txn_wdata[*] -> g1846xx__* (sky130_fd_sc_hd__a22o_1) -> u_request_queue_entries_q_reg[1/2/3][wdata][*]/D (sky130_fd_sc_hd__dfxtp_1). This indicates negative hold caused by insufficient launch-to-capture delay at the sequential data sink rather than long combinational path delay.

Power and area are well within HARD limits on the selected source build: die_area_mm2 = 0.1672 mm^2 and total_power_w = 0.03539 W, versus max 8.0 mm^2 and 2.0 W.

Repair strategy chosen: insert non-inverting buffers (data-sink-side) at the failing sequential D pins to add hold (early) delay while keeping setup impact minimal. Because setup currently has only ~0.011 ns margin on the worst path, we prefer the smallest localized change that directly targets hold at the endpoints showing violations: u_request_queue_entries_q_reg[1][wdata][1]/D and u_request_queue_entries_q_reg[1][wdata][14]/D (representative worst hold endpoints from the report excerpt). The provided buffer insertion eligibility lists these D pins for replacement of the immediate dfxtp_1 drive with an allowed sky130_fd_sc_hd__buf_* cell, using operation=insert_buffer.

Expected outcome: added delay at these D sinks should increase hold slack from approximately -0.051/-0.050 ns toward non-negative values, while any setup slack reduction should be limited because we are only affecting the short hold-critical fan-in to the same destination register pins and using the smallest viable buffer(s).
