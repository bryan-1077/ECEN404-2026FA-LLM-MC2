# Setup timing closure: passed

Setup timing passed: WNS 0.052 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.052
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[20]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.052 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[20]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__bufinv_16, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__a22o_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.06 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][15][21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__or3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.061 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][15][24]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__or3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.063 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `rsp_rdata_q_reg[16]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_4, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_6, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__nand4_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.064 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][15][23]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__or3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.068 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][15][25]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__or3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.071 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][15][22]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__or3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.073 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `rsp_rdata_q_reg[11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_4, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_6, sky130_fd_sc_hd__buf_6, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22o_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.073 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][15][11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__or3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__o2bb2ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. unknown (Investigate)
Slack: 0.069 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q_N`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][24]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a2bb2oi_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4b_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: Selected attempt 1 because all eligible presets (1-3) have no DRC/antenna violations but fail hold at 240MHz (negative hold slack) and also have negative setup WNS. Comparing setup, attempt 2 is slightly better on WNS (setup WNS −0.031 vs −0.186 in attempt 1, −0.041 in attempt 3), however attempt 2 has worse/less recoverable hold evidence: its most negative hold slacks are about −0.054 ns, while attempt 1’s worst hold slacks are about −0.055 ns (very similar) but attempt 1’s overall setup is far worse. Given the selection rules prioritize repairable hold when hold is violated, attempt 1 is judged marginally more recoverable because its hold violations are tightly clustered around −0.055 ns with less extreme negative hold excursions than attempt 2’s additional more severe cases (including some paths showing Hold term negative). Attempts 2 and 3 are worse due to either more setup slack impact (attempt 3) or less favorable hold evidence (attempt 2). Area/power are within limits for all; power/area headroom doesn’t differentiate meaningfully among the three.

Attempt 1 (preset): hold_violated; WNS -0.186; measurements {'die_area_mm2': 0.1538719504, 'total_power_w': 0.04070162, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS -0.031; measurements {'die_area_mm2': 0.1672266336, 'total_power_w': 0.04088599, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.041; measurements {'die_area_mm2': 0.183084968, 'total_power_w': 0.04101453, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.052; measurements {'die_area_mm2': 0.1538719504, 'total_power_w': 0.04077432, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair target: Attempt 1 build_GDSII_sa745351_240MHz_01 as the sole eligible best checkpoint with complete geometry/setup/hold/power/area evidence.

Measured status (postroute, period = 4.1667 ns):
- Setup: worst WNS = -0.186 ns (failed). The critical failing path shown is Path 1: service_addr_q_reg[0]/Q → rsp_rdata_q_reg[10]/D with -0.186 ns slack. The dominant delay segment is through the logic cone near the end: g184844__1881 (sky130_fd_sc_hd__a22oi_1) has 1.419 ns delay and is directly before g184603__1666 (sky130_fd_sc_hd__nand2_1, 0.125 ns) and then rsp_rdata_q_reg[10] (dfxtp_1).
- Hold: worst WNS = -0.055 ns (failed). The most clearly identified violating hold paths are for u_request_queue_entries_q_reg[*][wdata][*]/D at the sequential sink, driven by txn_wdata[*]. In Path 1, the required hold time is 0.154 ns while arrival is 0.098 ns, giving slack = -0.055 ns. The last comb stage immediately before the sink is g184934__9945 (sky130_fd_sc_hd__a22o_1) with 0.098 ns delay; then u_request_queue_entries_q_reg[0][wdata][24] uses sky130_fd_sc_hd__dfxtp_1.
- Geometry/DRC: die_area is 0.1539 mm^2 and DRC has no violations.
- Power: total power 0.0407 W, far below 2 W limit.

Repair strategy chosen (smallest evidence-based legal step): fix the hold violations first by *inserting non-inverting buffers at the violating sequential data sinks* for the txn_wdata → u_request_queue_entries_q_reg paths. This should increase the arrival time at the sequential D inputs (improving hold slack) while not changing the clock/reset network. Because the available evidence shows the setup failure is on a different endpoint group (rsp_rdata_q_reg[*]), this buffering is expected to primarily affect the request_queue_entries data cone and is less likely to worsen the rsp_rdata_q_reg setup-critical path than resizing deep combinational logic.

Why this is the best legal move with available actions: the buffer insertion options provided are only eligible at D pins of u_request_queue_entries_q_reg[*][wdata][*]/D, and the failing hold report pin is exactly of that form (u_request_queue_entries_q_reg[...][wdata][...]/D). Inserting a buffer there is the direct, targeted way to add delay at the sequential sink required for hold repair, without needing geometry of routing details for a specific combinational cell resize.

Proposed action is therefore to insert a non-inverting buffer on one of the worst/most explicitly shown violating hold sinks: u_request_queue_entries_q_reg[0][wdata][24]/D (holds -0.055 ns in Path 1). If this successfully brings that path to non-negative hold slack, it is a strong first indicator the clustered hold failures may be mitigated; if not, a second iteration would target another violating sink pin from the same hold report using the remaining eligible buffer insertion locations.

Expected tradeoff after execution: buffering at the request_queue_entries D pins should improve hold slack (move arrival later), and may reduce setup margin for those endpoints (setup can tighten when added delay is at the D). However, the global setup failing endpoint evidence is for rsp_rdata_q_reg[10]/D with -0.186 ns; this plan avoids touching that cone directly, aiming to preserve setup while the executor reruns full setup/hold checks.
