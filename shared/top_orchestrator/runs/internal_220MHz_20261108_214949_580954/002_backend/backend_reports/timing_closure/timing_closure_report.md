# Setup timing closure: passed

Setup timing passed: WNS 0.846 ns at 4.545 ns.

Run: `target_220MHz`

# Timing Closure Recommendation Report

Target: 4.545 ns (220.000 MHz)
WNS: 0.846
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_cycles_left_q_reg[0]/Q -> bank_mem_reg[0][6][11]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.846 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.849 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][8]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.85 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][23]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.855 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.855 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][30]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.855 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][25]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.857 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.861 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][24]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.862 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][26]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.866 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `bank_mem_reg[0][6][10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. All eligible presets (1–3) have zero DRC and antenna violations and are within die-area/power limits, but all show negative hold slack at the target period (attempt 1 hold WNS -0.035 ns; attempt 2 hold WNS -0.034 ns; attempt 3 hold WNS -0.009 ns). However, attempt 3 is also much worse on setup (setup WNS 0.139 ns vs. attempt 1: 0.239 ns; attempt 2: 0.850 ns). Since the rule prefers passing setup over failing setup (and then highest setup slack), attempt 2 is favored. Between attempts 1 and 2, setup is dramatically better for attempt 2 (0.850 ns vs 0.239 ns), while hold slack is essentially the same (both ~-0.034 ns), implying similar recovery difficulty, with attempt 2 also staying within area/power headroom.

Attempt 1 (preset): hold_violated; WNS 0.239; measurements {'die_area_mm2': 0.051715224, 'total_power_w': 0.01147232, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.85; measurements {'die_area_mm2': 0.0559542896, 'total_power_w': 0.01145933, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.139; measurements {'die_area_mm2': 0.061146144, 'total_power_w': 0.0116342, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.846; measurements {'die_area_mm2': 0.0559542896, 'total_power_w': 0.0115149, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair attempt/build: build_GDSII_sa741345_220MHz_02 (source_attempt=2). Measured setup is passing with comfortable positive slack (e.g., Path 1 slack +0.850 ns; target period 4.545 ns with uncertainty 0.100 ns). However, measured hold is failing with WNS about -0.034 ns. The hold violations are clustered on very short paths into u_request_queue_entries_q_reg[*][wdata][*]/D, with the endpoint receiving only ~0.099 ns data arrival against a required time ~0.133 ns (e.g., hold Path 1: Arrival 0.099 ns, Required 0.133 ns, Slack -0.034 ns). Geometry evidence from the included reports shows no DRC violations and die area/power are far inside limits (die_area_mm2=0.05595; total_power_w=0.01146), so we can afford small timing-only changes.

What to repair and why: To fix negative hold while preserving passing setup, the most targeted and controllable option is inserting extra non-inverting delay at the sequential data sinks on the failing hold paths. The failing hold endpoints are u_request_queue_entries_q_reg[0][wdata][12]/D and u_request_queue_entries_q_reg[3][wdata][12]/D (and similarly wdata=16/20), each fed through a22o_1 (e.g., g45790__4733 / g45979__6260 with sky130_fd_sc_hd__a22o_1 delay about 0.099 ns before reaching the destination flip-flop). Adding a small buffer on the endpoint D path should increase data arrival at the capturing flop for early-mode checks (hold), while the setup impact is expected to be small because setup slack is large (~0.85 ns on the shown worst setup paths).
