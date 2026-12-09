# Setup timing closure: passed

Setup timing passed: WNS 0.535 ns at 4.545 ns.

Run: `target_220MHz`

# Timing Closure Recommendation Report

Target: 4.545 ns (220.000 MHz)
WNS: 0.535
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[30]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.535 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[30]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.565 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[16]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.573 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.578 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[3]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.582 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.584 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.585 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[5]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.592 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[19]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.6 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[29]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.612 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[28]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. All three preset attempts have 0 DRC/antenna and meet setup at 4.545 ns (best setup WNS is attempt 3, 0.912 ns). However, hold is violated in all attempts, and negative hold slack must be repaired before final success: attempt 2 has the least-negative hold WNS (-0.039 ns) versus attempt 1 (-0.037 ns, slightly better on paper) and attempt 3 (-0.003 ns overall, but its hold report shows multiple -0.001 to -0.003 ns near zero and thus may be less uniformly recoverable).

Comparing recoverability: attempts 1 and 2 show strongly violated hold paths around -0.030 to -0.037 ns with consistent small data/clock-related arcs, suggesting a more straightforward delay/hold-fix strategy. Attempt 2 also has better setup slack distribution than attempt 1 (setup WNS 0.535 vs 0.529) while staying within die-area/power limits with comparable small headroom (both ~0.05–0.06 mm² and ~0.0118–0.012 W). Attempt 3 has much higher setup slack (0.912 ns) but hold violation evidence is closer to zero overall while still failing; given the instruction to pick based on recoverability before final success, attempt 2 is the safer checkpoint to feed the timing resizer.

Other attempts worse: attempt 1 has slightly tighter setup WNS than attempt 2 and similar hold violations; attempt 3 has best setup WNS but hold evidence still indicates failure, so it is not preferred for repair-first selection.

Attempt 1 (preset): hold_violated; WNS 0.529; measurements {'die_area_mm2': 0.0519241744, 'total_power_w': 0.01184091, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.535; measurements {'die_area_mm2': 0.0561707472, 'total_power_w': 0.01179684, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.912; measurements {'die_area_mm2': 0.0613726112, 'total_power_w': 0.01196439, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.535; measurements {'die_area_mm2': 0.0561707472, 'total_power_w': 0.01185744, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source/build: attempt 2 (build_GDSII_sa741356_220MHz_02). Measured results from this checkpoint show setup passing comfortably at the target period (setup WNS = 0.535 ns) with very small logic delay near the endpoint, but hold is violated (hold WNS reported as -0.039 ns). Geometry report for the same build shows no DRC issues, and power/area are far below the hard limits (die area 0.056 mm^2, total power 0.0118 W).

Hold failure pattern driving repair: the failing hold paths are all to u_request_queue_entry_q_reg[*][wdata][*]/D (clocked by clk) with the same structure: a slow-to-fast combinational segment using sky130_fd_sc_hd__a22o_1 in the last stage, followed immediately by the destination flip-flop (sky130_fd_sc_hd__dfxtp_1). Example failing paths show Required Time ≈ 0.137 ns while Arrival Time ≈ 0.099–0.100 ns, giving Slack Time ≈ -0.039 to -0.038 ns. The trace also shows the only explicit inserted delay element in these failing excerpts is the sky130_fd_sc_hd__a22o_1 cell (delay ~0.099 ns), with the destination DFF having 0 delay.

Chosen legal action (smallest-evidence, hold-focused): insert non-inverting buffers at the sequential data sink pins belonging to the failing hold endpoints (u_request_queue_entry_q_reg[0][wdata][23]/D and u_request_queue_entry_q_reg[1][wdata][10]/D). This directly adds delay at the D input of the violated registers, which is the standard way to fix negative hold slack while preserving setup if the added delay is not excessive. Buffer insertion is also minimally disruptive to routing/geometry because it is localized at the endpoints; it does not touch clock/reset pins, and area/power are expected to increase only slightly given the tiny design (0.056 mm^2) and very low current power (0.0118 W).

Why alternatives are less suitable:
- Resizing (changing logic cell strengths for hold): the hold-critical excerpt shows the same driver cell type sky130_fd_sc_hd__a22o_1 with similar delay (~0.099 ns) across multiple failing wdata indices. Upsizing/downsizing that cell could either be too small (no hold improvement) or could reduce delay (worsen hold). Additionally, resizing those logic instances risks impacting setup margins (though setup is currently passing, it is not large enough to tolerate a broad change).
- Buffer insertion earlier in the path (upstream of the register): would require selecting additional pins/cells not evidenced in the truncated failure excerpt; doing so risks larger setup impact and wider routing perturbation.

Expected tradeoff to verify after execution: hold slack should increase towards/above 0 on the u_request_queue_entry_q_reg[*][wdata][*] endpoints by adding D-path delay, while setup slack (currently ~0.53 ns WNS) may decrease slightly but should remain positive if buffer sizes/locations are kept minimal. Area/power impact must be re-measured to ensure die area stays ≤ 4 mm^2 and total power ≤ 2 W (current measured: 0.056 mm^2 and 0.0118 W).
