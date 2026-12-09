# Setup timing closure: passed

Setup timing passed: WNS 0.422 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.422
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[3]/Q -> rsp_rdata_q_reg[12]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.422 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[12]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.433 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.488 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[17]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.508 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.509 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[8]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.51 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[24]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.513 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[6]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.521 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.541 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.549 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[26]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o221ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. All three eligible presets have 0 DRC and 0 antenna violations and meet setup (all show positive setup WNS around 0.34–0.42 ns at 4.1667 ns period). However, all three have negative hold slack, meaning they require hold recovery. Attempt 2 is the best tradeoff because it has the highest setup WNS (0.423 ns) among the failing-hold options and the hold slack is the least negative (hold WNS -0.027 ns, vs -0.032 ns for attempt 1 and -0.009 ns for attempt 3). Attempt 3 has better hold slack (closer to 0), but it has noticeably worse setup slack (setup WNS 0.342 ns) and thus less headroom if hold recovery impacts setup. Attempts 1 and 3 are therefore worse overall in the preferred ordering (prefer passing setup / highest setup slack) while keeping hold recovery feasible and still within die area/power limits for all attempts.

Attempt 1 (preset): hold_violated; WNS 0.341; measurements {'die_area_mm2': 0.0520286496, 'total_power_w': 0.01303503, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.423; measurements {'die_area_mm2': 0.056278976, 'total_power_w': 0.01296442, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.342; measurements {'die_area_mm2': 0.0614858448, 'total_power_w': 0.01318928, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): hold_violated; WNS 0.422; measurements {'die_area_mm2': 0.056278976, 'total_power_w': 0.01302611, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair on source build attempt 2 (build_GDSII_sa743283_240MHz_02) to fix negative hold slack while preserving passing setup. Measured setup at 4.1667ns shows positive WNS: e.g., Path 1 to rsp_rdata_q_reg[12]/D has setup slack +0.423ns (arrival 3.889ns, required 4.312ns) and similarly Paths 2/3/4 show +0.435/+0.490/+0.509ns. Geometry report for this build shows no DRC/antenna issues (geom.rpt: “No DRC violations were found”), and power/area are far below hard limits (die_area_mm2 0.0563, total_power_w 0.0130).

Hold is the only failing check on this build: hold_postroute.rpt reports multiple violated paths with small negative slack (hold WNS -0.027ns). The top violating paths share the same short structure: Beginpoint is txn_wdata[x] and the immediate combinational segment drives u_request_queue_entries_q_reg[*][wdata][*]/D with a small required early window (Required ~0.123–0.125ns) and Arrival ~0.099–0.100ns, yielding slack -0.024 to -0.027ns. In these paths, the combinational element is sky130_fd_sc_hd__a22o_1 (e.g., g62794__5107 / g62688__7410 / g62767__2883 / g62805__4733), followed immediately by the destination register u_request_queue_entries_q_reg[*]/D (sky130_fd_sc_hd__dfxtp_1). Because the data must not change “too early,” the standard physical fix is to add positive delay at these sequential data sinks.

Resize is unlikely to be the most surgical lever here because the hold violations occur at the direct source-to-sink gating instance (sky130_fd_sc_hd__a22o_1) with very small timing margin (~25–27ps), and changing logic depth/strength on those internal gates risks affecting the already-passing setup paths. Instead, we use the supported legal hold-fix mechanism available: insert non-inverting buffers on the failing data pins at the u_request_queue_entries_q_reg[*][wdata][*]/D endpoints. The buffer insertion choices provided target reg D pins (e.g., u_request_queue_entries_q_reg[0][wdata][18]/D etc.) and allow switching the buffer cell while preserving boolean function (data polarity is maintained as non-inverting).

Concretely, we target the worst/most clearly reported hold-violating sink pins: u_request_queue_entries_q_reg[0][wdata][18]/D and u_request_queue_entries_q_reg[3][wdata][13]/D (both show slack about -0.027 and -0.026 respectively in Paths 1 and 2). Adding delay at these D pins should increase the early arrival time seen by the hold checker (push it later), turning the negative slack to non-negative while minimally impacting unrelated setup paths (since setup is already comfortably positive at ~0.4–0.5ns). Area/power impact is expected to remain within limits because the design’s current die area is extremely small (~0.056mm²) and total power is ~0.013W, but it must be re-measured after execution per the flow constraints.

Attempt 5 (ai_resize): passed; WNS 0.422; measurements {'die_area_mm2': 0.056278976, 'total_power_w': 0.01147492, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair on the current best measured checkpoint: build_GDSII_sa743283_240MHz_ai_6d93a4a8_01 (attempt 4). Geometry (geom.rpt) for this build shows no DRC violations, and the design is well within hard limits (die_area_mm2=0.056278976, total_power_w=0.01302611).

Measured timing on this checkpoint: Setup passes with strong positive slack (e.g., Path 1..3 report setup slack +0.422ns to +0.488ns at the 4.1667ns period). Hold is failing (hold_postroute.rpt shows multiple endpoints with slack -0.000 (treated as failure) and -0.001; overall hold WNS is reported as -0.0). The earliest failing/most critical structure in the hold report is a very short source-to-sink chain: beginpoint txn_wdata[*] driving an immediate combinational gate sky130_fd_sc_hd__a22o_1 (e.g., g62764__7482, g62763__6131, g62726__8246, g62789__2802) directly into the sequential sink u_request_queue_entries_q_reg[*][wdata][*]/D (sky130_fd_sc_hd__dfxtp_1). The required early window is ~0.099–0.101ns with arrivals ~0.100–0.102ns, giving zero-to-slight negative hold slack.

Repair chosen: insert non-inverting buffers at the sequential data sinks for the hold-critical endpoints where the report shows the slack at the boundary (Path 1..4 show slack -0.000). This preserves boolean function polarity (non-inverting buffer at /D) while adding just enough data-path delay to push early arrivals later, addressing hold without relying on risky logic-depth changes that could disturb the already-comfortable setup.

Actions below implement the smallest supported experiment: two targeted buffer insertions at the D pins corresponding to the hold-violated sinks with the clearest negative/zero slack in the provided hold_postroute.rpt excerpt.
