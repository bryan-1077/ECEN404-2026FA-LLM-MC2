# Setup timing closure: passed

Setup timing passed: WNS 0.041 ns at 4.348 ns.

Run: `target_230MHz`

# Timing Closure Recommendation Report

Target: 4.348 ns (230.000 MHz)
WNS: 0.041
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[21]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.041 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.071 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[24]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. unknown (Investigate)
Slack: 0.087 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][col][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__a31oi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o221ai_2, sky130_fd_sc_hd__nand2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.092 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][15]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__a31oi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o221ai_2, sky130_fd_sc_hd__nand2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.095 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][row][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__a31oi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o221ai_2, sky130_fd_sc_hd__nand2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.101 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][27]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__a31oi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o221ai_2, sky130_fd_sc_hd__nand2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.105 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][is_write]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__a31oi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o221ai_2, sky130_fd_sc_hd__nand2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.105 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][col][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__a31oi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o221ai_2, sky130_fd_sc_hd__nand2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.106 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__a31oi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o221ai_2, sky130_fd_sc_hd__nand2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.107 ns
Path group: clk
Startpoint: `open_row_reg[1][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][8]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__a31oi_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__o221ai_2, sky130_fd_sc_hd__nand2_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: Selected attempt 1. All three eligible presets have zero DRC/antenna violations but fail hold at the requested period (negative hold WNS: attempt1 -0.036 ns, attempt2 -0.038 ns, attempt3 -0.024 ns). Among them, attempt 1 has the best setup outcome (attempt1 setup WNS +0.053 ns vs attempt2 +0.011 ns and attempt3 -0.013 ns). Although attempt 3 has less negative hold slack magnitude, it is worse on setup (violated), so attempt 1 is the best starting checkpoint for hold recovery while maintaining the highest likelihood of passing setup. Area/power are within limits for all; attempt 1 also has slightly better area/power than attempt 3 and similar to attempt 2.

Attempt 1 (preset): hold_violated; WNS 0.053; measurements {'die_area_mm2': 0.08905416, 'total_power_w': 0.02265921, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.011; measurements {'die_area_mm2': 0.0967096272, 'total_power_w': 0.02268364, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.013; measurements {'die_area_mm2': 0.1057145136, 'total_power_w': 0.02297444, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.041; measurements {'die_area_mm2': 0.08905416, 'total_power_w': 0.02273192, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source build: attempt 1 (build_GDSII_sa741381_230MHz_01). Measured evidence shows setup passes with WNS=+0.053 ns at target period 4.3478 ns, while hold fails with hold WNS=-0.036 ns.

Geometry check: ddr4_controller_top.geom.rpt reports “No DRC violations were found”, so we can focus on timing cell/delay changes without fear of DRC-driven reroute artifacts.

Hold failure characterization (hold_postroute.rpt, early -max_paths 10) shows the negative hold slack is very localized and very similar across multiple instances of the request-queue flip-flops: 
- Path 1: u_request_queue_entries_q_reg[2][wdata][18]/D has required 0.135 ns, arrival 0.099 ns, slack -0.036 ns. The only contributing combinational element in the violating path is g92354__1666 with cell sky130_fd_sc_hd__a22o_1 (delay ~0.098 ns) feeding directly into the destination flip-flop input.
- Path 2: u_request_queue_entries_q_reg[0][wdata][13]/D slack -0.035 ns; cell g92242__4319 is sky130_fd_sc_hd__a22o_1 with delay ~0.098 ns.
- Path 3: u_request_queue_entries_q_reg[2][wdata][2]/D slack -0.035 ns; cell g92340__1705 is sky130_fd_sc_hd__a22o_1 with delay ~0.100 ns.

Because these hold violations are between the same type of logic (sky130_fd_sc_hd__a22o_1) and the destination D pin with essentially no other logic stages on the early hold path, the most surgical fix is to *increase* hold path delay locally at that logic stage.

Resize plan: Convert the identified a22o_1 instances to a slower/taller variant allowed by resize_choices to increase early-path delay and eliminate the small negative hold slack (≈ -0.034 to -0.036 ns) while preserving the already-passing setup margin (setup WNS only 0.053 ns, so we avoid large upstream delay changes).

Targeted failing cells for resize (preserving Boolean function):
- g92354__1666: from sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_4 (allowed in resize_choices)
- g92242__4319: from sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_4 (allowed)
- g92340__1705: from sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_4 (allowed)

Expected impact (based on report topology, not yet measured): these swaps should add propagation delay on the early hold paths feeding the same class of destination regs. This should raise the early required/arrival balance (less negative slack), while setup should remain passing given the relatively small hold deficiency.

Area/power constraints: current measured die_area_mm2=0.08905416 and total_power_w=0.02265921 are far below hard limits (8.0 mm^2 and 2.0 W). Even if a22o_4 is somewhat larger/slower, we still expect to remain within limits, but must be re-measured after execution.
