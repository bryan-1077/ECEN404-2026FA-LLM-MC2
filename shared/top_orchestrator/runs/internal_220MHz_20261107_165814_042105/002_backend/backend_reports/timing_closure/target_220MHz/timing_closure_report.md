# Setup timing closure: passed

Setup timing passed: WNS 0.011 ns at 4.545 ns.

Run: `target_220MHz`

# Timing Closure Recommendation Report

Target: 4.545 ns (220.000 MHz)
WNS: 0.011
TNS: None
Violating paths: None
Worst category: unknown
Worst path: open_row_reg[0][1]/Q -> u_request_queue_entries_reg[3][wdata][10]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.011 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_reg[3][wdata][10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.03 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_reg[3][row][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.031 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `service_wdata_q_reg[15]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.031 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_reg[3][row][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.043 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_reg[3][bank][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.044 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `service_wdata_q_reg[10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.048 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_reg[3][wdata][2]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.048 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `service_wdata_q_reg[6]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.051 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_reg[2][wdata][18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.053 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_reg[3][wdata][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__o21bai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__a21oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. All eligible presets (1/2/3) have zero DRC/antenna violations but fail hold at the target period (negative hold WNS: -0.046 ns for attempt 1, -0.026 ns for attempt 2, -0.026 ns for attempt 3). Attempt 2 offers the best setup outcome (highest setup WNS, i.e., least negative: -0.018 ns vs -0.024 ns and -0.023 ns), while keeping area/power comfortably within limits for all options. Compared to attempt 1, attempt 2 improves both setup and hold margins. Attempt 3 has essentially the same hold WNS as attempt 2 but worse setup WNS, so it is less desirable.

Attempt 1 (preset): hold_violated; WNS -0.024; measurements {'die_area_mm2': 0.08905416, 'total_power_w': 0.02134818, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS -0.018; measurements {'die_area_mm2': 0.096567616, 'total_power_w': 0.02147312, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.023; measurements {'die_area_mm2': 0.1057145136, 'total_power_w': 0.02161494, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): hold_violated; WNS 0.009; measurements {'die_area_mm2': 0.096567616, 'total_power_w': 0.02149038, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source: attempt 2 / build_GDSII_sa739656_220MHz_02 (the only checkpoint to repair now). Geometry check: ddr4_controller_top.geom.rpt reports “No DRC violations were found”. Post-route timing at target_period_ns=4.545454545ns shows failing setup and hold: setup WNS = -0.018 ns (VIOLATED) driven by Path 1 ending at u_request_queue_req_valid_reg[0]/D, and hold WNS = -0.026 ns (VIOLATED) driven by very short early paths from txn_* to u_request_queue_entries_reg[*]/D where arrival is ~0.100–0.110 ns but required time is ~0.112–0.126 ns.

Motivating geometry/timing evidence for actions:

1) Setup-critical combinational chain contains several cells that are candidates for resizing. The worst setup path (Path 1) includes g105880__2883 as the last combinational stage before the destination flop: g105880__2883 is sky130_fd_sc_hd__o21ai_0 with a delay of 0.191 ns and arrival 4.731 ns at the endpoint. The next element is the endpoint register u_request_queue_req_valid_reg[0] (dfxtp_1). Reducing delay on this near-end stage is the most direct way to improve the -0.018 ns setup slack without needing large structural changes.

2) Hold failures are dominated by near-input short arcs to the u_request_queue_entries_reg flops. Example: Hold Path 1 is VIOLATED with slack -0.026 ns: txn_wdata[10] -> g106077__2346 (sky130_fd_sc_hd__a22o_1) delay 0.100 ns -> u_request_queue_entries_reg[3][wdata][10] D (dfxtp_1). Required time is 0.126 ns; arrival time is 0.100 ns plus uncertainty/hold components leading to -0.026. Other hold-violating paths similarly show g106042__5115 or g105949__3680 (sky130_fd_sc_hd__a22o_1) delays around 0.102–0.109 ns. To fix negative hold while preserving passing setup, the safest lever is to add non-inverting delay at the sequential data sinks (buffer insertion at the D pins of the destination flops). This increases hold slack while minimally impacting the long setup path margins if inserted only where needed (and these are hold-critical, very short paths).

3) Power/area constraints are comfortably met in this source build: die_area_mm2=0.096567616 and total_power_w=0.02147312 (both far under limits), so the additional delay from a small number of buffers/resizing should remain within limits after final re-measure.

Proposed legal, small experiment strategy:

- First, repair the worst setup slack by resizing a single late-stage gate on the worst setup path (g105880__2883: o21ai_0 -> o21ai_1/2/4 options are available). This targets the -0.018 ns setup violation with minimal fanout impact.
- Second, repair hold by inserting a non-inverting buffer at the D pin of the specific hold-violating sequential endpoint(s) that show the most negative slack (starting with u_request_queue_entries_reg[3][wdata][10]/D from Hold Path 1). Buffer insertion is applied only to sequential D pins (not clocks/resets), consistent with rules.

Expected tradeoff: resizing the near-end setup gate should improve setup slack (less negative or positive) but may slightly affect hold. Buffer insertion increases effective data delay at the sink, improving hold slack by counteracting early arrival while potentially reducing setup slack. The goal is to keep setup passing while making hold pass.

Attempt 5 (ai_resize): passed; WNS 0.011; measurements {'die_area_mm2': 0.096567616, 'total_power_w': 0.01870498, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source: attempt 4 / build_GDSII_sa739656_220MHz_ai_1a559c6e_01. Geometry: ddr4_controller_top.geom.rpt reports no DRC violations. Power/area are safely under hard limits (die_area_mm2=0.096567616; total_power_w=0.02149038). Timing at target_period_ns=4.545454545454546 shows setup passing (MET setup WNS ≈ +0.009 ns; e.g., Path 1 arrival 4.687 ns vs required 4.695 ns) but hold still slightly failing (hold WNS ≈ -0.001 ns).

Hold evidence (hold_postroute.rpt, best_build attempt 4): remaining worst hold violation is a very short near-input/near-sink arc: txn_wdata[25] -> g106013__1881 (sky130_fd_sc_hd__a22o_1) -> u_request_queue_entries_reg[1][wdata][25]/D (dfxtp_1). The report shows Required Time=0.100 ns, Arrival Time=0.099 ns, and Slack Time=-0.001 ns for Path 1.

Corrected repair experiment (remove duplicate buffers): insert exactly one non-inverting buffer at this most-negative hold endpoint D pin, using an allowed buffer cell choice, to add the minimal extra data delay needed for hold closure while relying on the fact that setup is already comfortably positive (+0.009 ns WNS) at this checkpoint.
