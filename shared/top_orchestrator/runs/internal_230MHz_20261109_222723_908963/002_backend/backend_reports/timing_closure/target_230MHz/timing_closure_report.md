# Setup timing closure: passed

Setup timing passed: WNS 0.113 ns at 4.348 ns.

Run: `target_230MHz`

# Timing Closure Recommendation Report

Target: 4.348 ns (230.000 MHz)
WNS: 0.113
TNS: None
Violating paths: None
Worst category: unknown
Worst path: service_pending_q_reg/Q -> rsp_rdata_q_reg[27]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.113 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[27]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.116 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.118 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[29]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.125 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[26]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.125 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.143 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[22]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.147 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[12]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.156 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[4]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.171 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[19]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.174 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[8]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__clkbuf_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 3: All three eligible presets have zero DRC and antenna violations and are within area/power limits, but none pass hold at the target period (hold WNS is negative in all cases). Attempt 3 is the best choice because it has the highest setup WNS among the three (setup WNS 0.083 ns vs 0.081 ns for attempt 2 and 0.061 ns for attempt 1) while also having the least-negative hold WNS (hold WNS -0.023 ns vs -0.030 ns for attempt 2 and -0.035 ns for attempt 1). Attempts 1 and 2 are worse due to either substantially weaker setup margin (attempt 1) and/or more negative hold slack (attempts 1 and 2). None are hold-recovered yet, but attempt 3 offers the smallest hold deficit and the best overall setup headroom, making it the most promising checkpoint for subsequent hold recovery.

Attempt 1 (preset): hold_violated; WNS 0.061; measurements {'die_area_mm2': 0.0521331248, 'total_power_w': 0.01217354, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.081; measurements {'die_area_mm2': 0.0563872048, 'total_power_w': 0.0121752, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.083; measurements {'die_area_mm2': 0.0615990784, 'total_power_w': 0.01233088, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): hold_violated; WNS 0.113; measurements {'die_area_mm2': 0.0615990784, 'total_power_w': 0.01239337, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected checkpoint: build_GDSII_sa743196_230MHz_03 (best measured eligible preset).

Measured results at this source attempt (setup passed, hold violated):
- Setup (post-route, target period 4.347826 ns): WNS = +0.083 ns (example critical paths to rsp_rdata_q_reg[0] and rsp_rdata_q_reg[26]/[29]/[19] show ~+0.083 to +0.148 ns slack; e.g., Path 1 has Required 4.498 ns, Arrival 4.414 ns, Slack +0.083 ns).
- Hold (post-route, early analysis): hold WNS = -0.023 ns, i.e., there is at least one violated hold path.
- Geometry/power: DRC clean (no DRC violations reported). Die area = 0.0615990784 mm^2, total post-route power = 0.01233088 W (both far below hard limits: <=4 mm^2, <=2 W).

Hold-motivating evidence and where it comes from:
- The failing early paths are extremely short/“local” between txn_* inputs and the D pins of u_request_queue_entries_reg[*] flops.
- Example violated hold paths show: Required Time ≈ 0.122 ns, Arrival Time ≈ 0.099–0.101 ns, yielding Hold Slack ≈ -0.021 to -0.023 ns.
- In the detailed table, the combinational element immediately before the destination flop D is the cell sky130_fd_sc_hd__a22o_1 (e.g., instance g46112__5122: txn_addr[1] -> B2^ -> X^ via a22o_1 with delay 0.099 ns, then u_request_queue_entries_reg[0][col][1]/D has 0 delay). This indicates the most direct way to fix negative hold is to add delay at the sequential data sink (u_request_queue_entries_reg[*]/D), not touch the clock/reset.

Action choice (goal: repair hold while preserving the already-passing setup):
- I will insert non-inverting buffers on the violating data paths at the sequential endpoints (the D pins listed in buffer_choices). This increases early arrival time at the destination flop, improving hold slack, and should have limited impact on setup because the design already has positive setup headroom (~0.083 ns WNS at this period).
- To keep the experiment minimal and evidence-based, I start with the most directly evidenced violating endpoint: u_request_queue_entries_reg[0][col][1]/D (Path 1 in hold_postroute.rpt has the worst slack of -0.023 ns).

Why these specific cells/pins:
- buffer_choices explicitly allows inserting sky130_fd_sc_hd__buf_* on u_request_queue_entries_reg[0][col][1]/D when the original driver cell is sky130_fd_sc_hd__dfxtp_1.
- Adding a buffer on this pin creates added delay in the earliest part of the path (exactly what hold cares about) without changing the logical function (non-inverting buffer).

Attempt 5 (ai_resize): passed; WNS 0.113; measurements {'die_area_mm2': 0.0615990784, 'total_power_w': 0.01239649, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source/checkpoint: build_GDSII_sa743196_230MHz_ai_381e2633_01 (attempt 4, derived from best eligible build attempt 3) is the current one to fix.

Measured status at source:
- Setup (post-route, period = 4.347826 ns): WNS is positive; example detailed paths to rsp_rdata_q_reg[*]/D show slack around +0.113 to +0.118 ns (e.g., Path 1: Required 4.503 ns, Arrival 4.390 ns, Slack +0.113 ns; Path 2: Slack +0.116 ns).
- Hold (early, post-route): hold WNS is reported as -0.0 (i.e., at least one hold path is failing at the resolution shown). The hold_postroute.rpt table provides specific failing endpoints.
- Geometry/power limits are safely satisfied at this source: die area 0.0615990784 mm^2 and total post-route power 0.01239337 W (both well under hard limits <= 4 mm^2 and <= 2 W). Geometry report indicates no DRC violations.

Hold-motivating evidence (why we act on u_request_queue_entries_reg[*]/D):
- hold_postroute.rpt shows a directly failing short path into the D pin of u_request_queue_entries_reg[0][col][1]. In Path 2: Endpoint u_request_queue_entries_reg[0][col][1]/D, Beginpoint txn_addr[1], Arrival Time 0.196 ns vs Required 0.126 ns leads to Hold Slack -0.005 ns (the report indicates overall hold WNS is negative/failed).
- The table shows the last combinational stage feeding that D pin is sky130_fd_sc_hd__a22o_1 (instance g46112__5122) with FE_ECOC0_n_619 (sky130_fd_sc_hd__buf_4) upstream; then the flop D is sky130_fd_sc_hd__dfxtp_1 with 0 additional delay.

Decision / repair choice:
- Because the violating behavior is dominated by the “very local” combinational-to-flop timing into u_request_queue_entries_reg[*]/D, the lowest-risk legal fix is to add non-inverting delay at the sequential data sink (flop D) rather than touching the clock/reset network.
- buffer_choices explicitly permits inserting sky130_fd_sc_hd__buf_* at u_request_queue_entries_reg[0][col][1]/D when the existing D cell is sky130_fd_sc_hd__dfxtp_1.
- Therefore, we insert a single non-inverting buffer on u_request_queue_entries_reg[0][col][1]/D to increase early arrival and repair the negative hold slack while preserving the already-passing setup slack observed for this source.

Actions are kept minimal: one targeted buffer insertion at the hold-critical endpoint u_request_queue_entries_reg[0][col][1]/D (Path 2 in hold_postroute.rpt).
