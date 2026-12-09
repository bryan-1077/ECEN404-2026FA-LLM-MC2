# Setup timing closure: passed

Setup timing passed: WNS 0.030 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.03
TNS: None
Violating paths: None
Worst category: unknown
Worst path: open_row_reg[0][0]/Q -> service_wdata_q_reg[2]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.052 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `bank_mem_reg[1][7][19]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.055 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `bank_mem_reg[1][7][18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.056 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `bank_mem_reg[1][7][28]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.056 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `bank_mem_reg[1][7][14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.057 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `bank_mem_reg[1][7][27]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. unknown (Investigate)
Slack: 0.03 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `service_wdata_q_reg[2]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__o32a_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.03 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `service_wdata_q_reg[4]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__o32a_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.033 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `service_wdata_q_reg[3]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__o32a_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.036 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `service_wdata_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__o32a_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.038 ns
Path group: clk
Startpoint: `open_row_reg[0][0]/Q`
Endpoint: `service_wdata_q_reg[30]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__o32a_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 3: Eligible attempts (0 DRC/antenna) are 1, 2, and 3. All three fail hold at 4.1667ns (hold_wns<0), so selection is based on best chance of recovery: attempt 3 has the least-negative hold slack (hold_wns ≈ -0.014ns) versus attempt 2 (≈ -0.067ns) and attempt 1 (≈ -0.034ns). Setup is also better in attempt 2 (setup_wns ≈ +0.074ns) than attempt 1 (≈ -0.015ns) and attempt 3 (≈ +0.028ns), but since hold recovery is required to reach final success, attempt 3 is preferred due to its much smaller negative hold margin. Area/power are within limits for all and do not change the ranking materially (all are comfortably below max).

Attempt 1 (preset): hold_violated; WNS -0.015; measurements {'die_area_mm2': 0.0887801472, 'total_power_w': 0.02341933, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.074; measurements {'die_area_mm2': 0.0962835936, 'total_power_w': 0.02361563, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.028; measurements {'die_area_mm2': 0.105269712, 'total_power_w': 0.02368356, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.03; measurements {'die_area_mm2': 0.105269712, 'total_power_w': 0.023755, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair target: fix negative hold slack in build_GDSII_sa745492_240MHz_03 (attempt 3 / only eligible DRC clean checkpoint).

Measured results at the selected checkpoint (attempt 3):
Setup: PASSED. Worst/critical paths show small positive slack (e.g., Path 1 service_wdata_q_reg[2]/CLK has setup slack = +0.028 ns; Path 8 bank_mem_reg[1][7][14]/CLK has setup slack = +0.054 ns). 
Hold: FAILED. Multiple early paths have negative hold slack: Path 1 u_request_queue_entries_q_reg[3][is_write]/D has Hold slack = -0.014 ns; Path 2 u_request_queue_entries_q_reg[0][col][1]/D has Hold slack = -0.014 ns; Path 3 u_request_queue_entries_q_reg[2][wdata][23]/D has Hold slack = -0.014 ns (and similarly for other listed violated paths). 

Geometry/power/area constraints at this checkpoint:
DRC: No DRC violations found (geom.rpt).
Die area: 0.105269712 mm^2 (well below 4 mm^2).
Total power: 0.02368356 W (well below 2 W).

What is motivating the action:
The violated hold paths are extremely short (required time ~0.112–0.114 ns, arrival ~0.098–0.100 ns) and each shows the same structure: a combinational gate (sky130_fd_sc_hd__a22o_1) feeds directly into a flip-flop D (sky130_fd_sc_hd__dfxtp_1 or dfxtp_2) with essentially zero additional internal delay at the endpoint register D. This indicates the sink register is too early relative to the launching control signal.

Therefore, the smallest/evidence-based legal repair is to add non-inverting data delay at the sequential sinks implicated in the hold violations using an allowed buffer insertion at the register D pins.

Proposed single-step experiment (buffer insertion only; no cell function changes; do not buffer clock/reset):
Insert buffers on the D pins of the specific u_request_queue_entries_q_reg flops that appear in the earliest violated hold paths, starting with the most common endpoint type (dfxtp_1 on u_request_queue_entries_q_reg[..]/D). This should increase data arrival at the sink and lift hold slack toward/above 0 while preserving setup passing (since setup is already positive with several hundredths of ns margin at this checkpoint).

Expected tradeoff to be checked after execution:
- Hold slack should improve (less negative) because extra delay is added at the data sink.
- Setup slack may decrease because the same added delay also increases late data arrival; however current setup slack is positive (+0.028 to +0.055 ns on shown critical paths), so the buffer size/count must be minimal.
- Area/power should remain well under limits (already very low area/power), but must be re-measured post-action.

Why alternatives are less suitable:
- Resizing combinational gates in the setup-critical wdata path could risk consuming existing positive setup margin and does not directly target the specific ultra-short hold path structure. Also, the provided resize choices are not targeted to the a22o_1→dfxtp hold endpoints.
- Buffering many endpoints at once would be more likely to harm setup and power than a focused first experiment.
- Adjusting more distant logic in these hold paths is unlikely because the report shows most delay is from the endpoint-near gate and the sink register D is immediate (dfxtp delay at D is 0.000).

Cells/pins selected from report evidence:
Hold Path 1 endpoint: u_request_queue_entries_q_reg[3][is_write]/D (dfxtp_1).
Hold Path 2 endpoint: u_request_queue_entries_q_reg[0][col][1]/D (dfxtp_1).
Hold Path 3 endpoint: u_request_queue_entries_q_reg[2][wdata][23]/D (dfxtp_1).
These match buffer_choices eligibility for buffer insertion at those exact D pins.
