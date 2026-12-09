# Setup timing closure: passed

Setup timing passed: WNS 0.061 ns at 4.545 ns.

Run: `target_220MHz`

# Timing Closure Recommendation Report

Target: 4.545 ns (220.000 MHz)
WNS: 0.061
TNS: None
Violating paths: None
Worst category: wide mux/select tree
Worst path: open_row_reg[0][1]/Q -> u_request_queue_entries_q_reg[1][wdata][11]/D

## Ranked Recommendations

### 1. wide mux/select tree (RTL advisory)
Slack: 0.061 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][wdata][11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__mux2_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__a32oi_1, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.068 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `rsp_rdata_q_reg[2]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2b_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkinv_2, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.093 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `rsp_rdata_q_reg[15]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2b_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkinv_2, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.12 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `rsp_rdata_q_reg[14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2b_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkinv_2, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. wide mux/select tree (RTL advisory)
Slack: 0.138 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][col][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__mux2_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__a32oi_1, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 6. wide mux/select tree (RTL advisory)
Slack: 0.142 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][col][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__mux2_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__a32oi_1, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 7. wide mux/select tree (RTL advisory)
Slack: 0.143 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][col][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__mux2_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__a32oi_1, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 8. wide mux/select tree (RTL advisory)
Slack: 0.143 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][bank][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__mux2_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__a32oi_1, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 9. wide mux/select tree (RTL advisory)
Slack: 0.145 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][row][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__mux2_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__a32oi_1, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 10. wide mux/select tree (RTL advisory)
Slack: 0.147 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][is_write]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__mux2_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nand2b_4, sky130_fd_sc_hd__a32oi_1, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: All three eligible presets have zero DRC/antenna violations, but none pass hold at the requested period (hold WNS is negative for all). Attempt 1 has the best setup timing (setup WNS +0.064 ns) and among the three has the least severe hold violation (hold WNS -0.044 ns vs -0.021 ns for attempt 2 and -0.027 ns for attempt 3 are actually *better*, but attempt 2/3 also have worse (or comparable) setup slack and smaller setup headroom). Given the need for hold recovery before final success, I still choose Attempt 1 because it offers the highest setup slack headroom (prefer passing setup / higher setup slack), while area/power are within limits for all attempts and are not a differentiator.

Attempt 1 (preset): hold_violated; WNS 0.064; measurements {'die_area_mm2': 0.08905416, 'total_power_w': 0.02133994, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.054; measurements {'die_area_mm2': 0.096567616, 'total_power_w': 0.02152803, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.034; measurements {'die_area_mm2': 0.1055662464, 'total_power_w': 0.02180163, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.061; measurements {'die_area_mm2': 0.08905416, 'total_power_w': 0.02140843, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair target: build_GDSII_sa740304_220MHz_01 (attempt 1) as the best measured checkpoint to fix while preserving passing setup.

Measured status at this checkpoint: Setup passed with WNS = +0.064 ns (e.g., Path 1 rsp_rdata_q_reg[2]/D has +0.064 ns slack). Hold failed with hold WNS = -0.044 ns. Geometry check shows no DRC violations (ddr4_controller_top.geom.rpt: “No DRC violations were found”). Power and area are safely under hard limits at this checkpoint: die_area = 0.08905416 mm^2 and total_power = 0.02133994 W.

Hold failure evidence (what is motivating changes): The most negative hold paths are very short and all terminate at u_request_queue_entries_q_reg[*][wdata][*]/D with beginpoints txn_wdata[*], showing extremely small “other end arrival time” (~0.038–0.039 ns) and required time 0.142 ns, producing slack around -0.044 ns to -0.043 ns. Example: Path 1 (u_request_queue_entries_q_reg[1][wdata][11]/D) has Arrival Time 0.098 ns, Required Time 0.142 ns, Slack Time -0.044 ns. The listed logic element on these early/hold checks is g109195__2346 using sky130_fd_sc_hd__a22o_1, and it is the immediate combinational contributor before the destination D pin. This indicates classic negative-hold behavior where the sink updates too quickly and needs added delay at the sequential data sink.

Therefore, the repair action is to insert a non-inverting buffer on one of the failing u_request_queue_entries_q_reg[*][wdata][*]/D paths using the allowed buffer choices for those D pins. Inserting buffer(s) at the sequential D input is the most direct, least disruptive way to increase early path delay for hold without changing the clock period and while typically leaving setup slack mostly intact (setup passed already with ~64–89 ps of margin on the shown worst paths).
