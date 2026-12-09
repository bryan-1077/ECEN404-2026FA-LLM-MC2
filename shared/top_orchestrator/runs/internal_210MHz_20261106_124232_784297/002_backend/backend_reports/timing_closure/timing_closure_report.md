# Setup timing closure: passed

Setup timing passed: WNS 0.066 ns at 4.762 ns.

Run: `target_210MHz`

# Timing Closure Recommendation Report

Target: 4.762 ns (210.000 MHz)
WNS: 0.066
TNS: None
Violating paths: None
Worst category: unknown
Worst path: open_row_reg[1][1]/Q -> u_request_queue_entry_q_reg[2][is_write]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.066 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[2][is_write]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.072 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[0][wdata][7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.074 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[0][wdata][4]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.08 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[2][wdata][22]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.082 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[0][wdata][12]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.084 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[0][wdata][15]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.084 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[2][wdata][25]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.086 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[2][wdata][15]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.086 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[0][wdata][20]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.086 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entry_q_reg[2][wdata][14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and3_1, sky130_fd_sc_hd__a21boi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__a21o_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: All eligible presets have zero DRC/antenna violations, pass setup at 4.7619 ns (positive setup WNS around +0.057 to +0.066 ns), but all have negative hold WNS (hold violated). Since negative hold slack is eligible for recovery, select the checkpoint that offers the best balance: smallest worst/total negative hold slack and solid setup slack without running out of area/power headroom. Attempt 1 has hold WNS -0.058 ns (worst), attempt 2 has hold WNS -0.021 ns (least negative), and attempt 3 has hold WNS -0.026 ns. Therefore attempt 2 is the most recoverable despite hold violations. It also has good setup WNS (+0.066 ns) and within limits for area/power (die_area ~0.096 mm^2, power ~0.020 W), similar to others.

Attempt 1 (preset): hold_violated; WNS 0.057; measurements {'die_area_mm2': 0.0885123904, 'total_power_w': 0.02022422, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.066; measurements {'die_area_mm2': 0.0959995712, 'total_power_w': 0.02036202, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.06; measurements {'die_area_mm2': 0.1049731776, 'total_power_w': 0.0205013, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.066; measurements {'die_area_mm2': 0.0959995712, 'total_power_w': 0.02042007, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected source build: build_GDSII_sa738371_210MHz_02 (attempt 2). Measured evidence shows postroute setup passing at target period 4.7619 ns (example worst setup slack +0.066 ns on path to u_request_queue_entry_q_reg[2][is_write]), while hold is failing with hold WNS = -0.021 ns.

Geometry / DRC: reports/ddr4_controller_top.geom.rpt for this build reports “No DRC violations were found”, indicating we can safely adjust local data timing without anticipating DRC-side structural issues.

Failing hold paths (earliest/most critical): hold_postroute.rpt reports multiple violated hold checks where the endpoint is directly at u_request_queue_entry_q_reg[*][wdata][*]/D. For example:
- Path 1: endpoint u_request_queue_entry_q_reg[3][wdata][16]/D, beginpoint txn_wdata[16], required time 0.119 ns, arrival time 0.098 ns => hold slack -0.021 ns. The only logic between beginpoint and endpoint is g103273__1666 (sky130_fd_sc_hd__a22o_1 with delay 0.098 ns) followed by the destination flop (dfxtp_1).
- Similar magnitude violations appear for u_request_queue_entry_q_reg[0][wdata][29]/D with g103156__1617 (a22o_1) and slack -0.020 ns, and other u_request_queue_entry_q_reg[*][wdata][*] endpoints driven through g103245__1666, g103274__7410, etc., all with a22o_1 delays around ~0.099–0.101 ns and required time ~0.118–0.119 ns.

Setup is already close but passing: the same build has worst-case setup slack around +0.066 ns on the u_request_queue_entry_q_reg[2][is_write] path, with a long gate chain culminating in FE_OFC120_n_1956 (sky130_fd_sc_hd__inv_2) and then g103216__2346 (sky130_fd_sc_hd__a22o_1) before reaching u_request_queue_entry_q_reg[2][is_write]/D (dfxtp_1). This suggests that any hold repair should be minimally invasive to avoid consuming the small setup margin.

Power/area headroom: die_area_mm2 = 0.0959995712 and total_power_w = 0.02036202, both far below hard limits (<= 8.0 mm^2 and <= 2.0 W). Thus, we have headroom to insert small extra delay for hold repair.

Chosen repair strategy: insert non-inverting buffers at the sequential data sinks (the /D pins of the flops on the violated hold paths). This directly increases the data arrival time at the hold check endpoints (adds delay at the sequential sinks), which should reduce the magnitude of negative hold slack while typically having limited impact on setup compared to aggressive cell upsizing throughout the combinational path. We avoid buffering clock or reset pins.

Among allowed buffer options, no per-pin buffer sizes/delays are provided in the evidence; therefore we select the smallest available legal buffer option family per affected /D pin using buffer_choices (sky130_fd_sc_hd__buf_1, buf_2, buf_4, etc.). We start with the lightest legal buffers (buf_1) for a small, evidence-based experiment on the worst hold endpoint (u_request_queue_entry_q_reg[3][wdata][16]/D with slack -0.021 ns). If setup remains passing after this single change, further endpoints can be buffered similarly in subsequent iterations.
