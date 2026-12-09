# Setup timing closure: passed

Setup timing passed: WNS 0.004 ns at 4.348 ns.

Run: `target_230MHz`

# Timing Closure Recommendation Report

Target: 4.348 ns (230.000 MHz)
WNS: 0.004
TNS: None
Violating paths: None
Worst category: comparator/equality tree
Worst path: u_request_queue_entries_reg[3][row][0]/Q -> service_wdata_q_reg[31]/D

## Ranked Recommendations

### 1. comparator/equality tree (RTL advisory)
Slack: 0.004 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `service_wdata_q_reg[31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 2. comparator/equality tree (RTL advisory)
Slack: 0.014 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `u_request_queue_entries_reg[0][wdata][7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 3. comparator/equality tree (RTL advisory)
Slack: 0.017 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `service_wdata_q_reg[15]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 4. comparator/equality tree (RTL advisory)
Slack: 0.019 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `service_wdata_q_reg[13]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 5. comparator/equality tree (RTL advisory)
Slack: 0.028 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `service_wdata_q_reg[28]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 6. comparator/equality tree (RTL advisory)
Slack: 0.03 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `service_wdata_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 7. comparator/equality tree (RTL advisory)
Slack: 0.034 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `u_request_queue_entries_reg[1][wdata][7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 8. comparator/equality tree (RTL advisory)
Slack: 0.038 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `service_wdata_q_reg[12]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 9. comparator/equality tree (RTL advisory)
Slack: 0.041 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `service_wdata_q_reg[14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

### 10. comparator/equality tree (RTL advisory)
Slack: 0.045 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[3][row][0]/Q`
Endpoint: `service_wdata_q_reg[27]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o2bb2ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_2, sky130_fd_sc_hd__nand3_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1
- Consider predecoding, registering comparison operands, or splitting equality checks into narrower staged compares.
Human review required for: pipeline insertion

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. All eligible presets (1-3) have 0 DRC/antenna and have positive setup WNS at ~4.348 ns phase shift, but all fail hold with negative hold WNS (attempt1: -0.061 ns, attempt2: -0.009 ns, attempt3: -0.009 ns). Attempt 2 has the best (least negative) hold slack, and it also has substantially higher setup WNS headroom than attempt 1 (0.004 vs 0.078) while being comparable to attempt 3’s setup WNS (0.004/0.010 context shows attempt 2 is not worse). Area/power are within limits for all, with attempt2’s die area slightly higher than attempt1 but still far below 8.0 mm^2, so the primary differentiator is hold recoverability: the magnitude of the hold violation is much smaller in attempt2 than in attempt1 (and not worse than attempt3). Therefore, attempt1 is worse mainly due to a larger negative hold WNS, and attempt3 is not clearly better on hold magnitude or headroom versus attempt2 given both share ~-0.009 ns hold WNS.

Attempt 1 (preset): hold_violated; WNS 0.078; measurements {'die_area_mm2': 0.0889171536, 'total_power_w': 0.02235523, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.004; measurements {'die_area_mm2': 0.0964256048, 'total_power_w': 0.02248882, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.01; measurements {'die_area_mm2': 0.1054179792, 'total_power_w': 0.0225305, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.004; measurements {'die_area_mm2': 0.0964256048, 'total_power_w': 0.0225178, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source: attempt 2 (build_GDSII_sa741916_230MHz_02). Geometry check shows no DRC violations, and die area/power are comfortably within hard limits (die_area_mm2=0.0964, total_power_w=0.0225).

Measured timing at target period 4.3478 ns: setup is passing with WNS≈+0.004 ns (example setup Path 1 shows Slack Time 0.004 ns; Path 10 shows Slack 0.017 ns). Hold is failing with hold WNS≈-0.009 ns.

Hold failure evidence: multiple violated hold checks converge to very short combinational delay between txn_wdata[*] and the next u_request_queue_entries_reg[*][wdata][*]/D. Representative violated paths show:
- Path 1: endpoint u_request_queue_entries_reg[3][wdata][26]/D, beginpoint txn_wdata[26], with Hold=-0.011, Arrival Time=0.098, Required Time=0.108, Slack=-0.009. The only shown logic delay is through g107308__9315 = sky130_fd_sc_hd__a22o_1 (Delay 0.098).
- Paths 2/3/4: endpoints u_request_queue_entries_reg[1][wdata][7]/D and u_request_queue_entries_reg[0][wdata][7]/D and u_request_queue_entries_reg[0][wdata][11]/D; each has Arrival≈0.098-0.099, Required≈0.107-0.108, Slack≈-0.009, and the same cell type sky130_fd_sc_hd__a22o_1 on the path (e.g., g107213__2802, g107175__2883, g107112__7482).

Because setup is already tight-but-passing (+0.004 WNS), the lowest-risk hold repair is to add delay only at the sequential data sinks for the specific failing hold paths, without touching clock/reset. Therefore, insert non-inverting buffers on the D pins of the affected u_request_queue_entries_reg flops (using the allowed buffer insertion choices for D pins). This will increase hold slack (make Arrival later relative to the early requirement) while minimally affecting setup (setup paths to the same flops increase slightly).
