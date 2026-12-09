# Setup timing closure: passed

Setup timing passed: WNS 0.010 ns at 4.348 ns.

Run: `target_230MHz`

# Timing Closure Recommendation Report

Target: 4.348 ns (230.000 MHz)
WNS: 0.01
TNS: None
Violating paths: None
Worst category: unknown
Worst path: u_request_queue_entries_q_reg[0][bank][1]/Q -> u_request_queue_entries_q_reg[2][row][0]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.01 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][row][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.022 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][26]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.023 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][bank][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.026 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.027 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][row][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.027 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][bank][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.029 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][row][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.029 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][5]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.031 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.031 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[0][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][bank][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__o31a_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand4_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: Selected attempt 1. It has zero DRC and zero antenna violations, is the only preset with valid hold evidence at the target period (hold_wns_ns=+0.102 ns, all shown paths MET) while setup is the bottleneck (setup_wns_ns=-0.033 ns). Attempt 2 and 3 both show hold violations (hold_wns_ns=-0.045 ns and -0.035 ns respectively), making them ineligible for successful final timing without hold repair. Compared across eligible candidates, attempt 1 also stays within die-area/power limits; its small negative setup slack (~-0.033 ns) is expected to be more recoverable than the systematic hold failures seen in attempts 2/3.

Attempt 1 (preset): violated; WNS -0.033; measurements {'die_area_mm2': 0.153512856, 'total_power_w': 0.0388889, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS -0.05; measurements {'die_area_mm2': 0.1666654704, 'total_power_w': 0.03893351, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.0; measurements {'die_area_mm2': 0.1824975296, 'total_power_w': 0.03928784, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.01; measurements {'die_area_mm2': 0.153512856, 'total_power_w': 0.03372001, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected checkpoint/source: attempt 1 (build_GDSII_sa741271_230MHz_01_physical_27682529_01). Geometry: no DRC violations reported (geom.rpt). Power/area: die_area=0.1535 mm^2, total_power=0.0389 W, both comfortably within hard limits.

Measured timing at the selected checkpoint:
- Setup (timing_postroute.rpt): WNS=-0.033 ns. Multiple violating setup paths are shown; the most critical include:
  - Path 1: u_request_queue_entries_q_reg[3][wdata][26]/D with beginpoint u_request_queue_entries_q_reg[0][bank][1]/Q. Arrival=4.746 ns, Required=4.714 ns, Slack=-0.033 ns. The combinational segment ends with g182229__8428 (sky130_fd_sc_hd__a22o_1) then FE_OFC170_n_3672 (sky130_fd_sc_hd__buf_4, 0.436 delay), finishing into the endpoint D.
  - Path 2: rsp_rdata_q_reg[4]/D slack=-0.028 ns, with a large contributor g182114__7098 (sky130_fd_sc_hd__a22oi_2, delay=1.021, arrival time 4.532->4.504 required).
  - Path 10: u_request_queue_entries_q_reg[3][wdata][13]/D slack=-0.016 ns, similar structure with FE_OFC170_n_3672 (sky130_fd_sc_hd__buf_4) and g182215__4733 (sky130_fd_sc_hd__a22o_1) before the endpoint D.
- Hold (hold_postroute.rpt): all shown hold checks are MET with positive slack (e.g., ~0.121/0.123/0.124 ns). Therefore, the immediate need is improving setup slack while staying hold-clean.

Repair strategy (small, evidence-based): target the largest visible setup contributors on the failing path(s) using allowed cell resizes only (no clock/reset buffering, no illegal buffer insertion). The most timing-expensive cells called out in the violating setup paths are FE_OFC170_n_3672 (sky130_fd_sc_hd__buf_4, delay=0.436 on Path 1) and specific AO/AO-family cells like g182114__7098 (sky130_fd_sc_hd__a22oi_2, delay=1.021 on Path 2) and several logic gates earlier in the path. Resizing these (to faster variants from resize_choices) should reduce path arrival time; since hold currently has positive slack across examples, small setup improvements are expected to not jeopardize hold (but must be re-measured by the executor).

Therefore, I propose a minimal two-resize set focusing on the explicitly largest-delay cells within the shown violating setup paths, staying within the provided resize_choices. No buffer insertions are scheduled because hold is already MET and buffer insertion would generally add delay at sequential D sinks and could worsen hold closure.
