# Setup timing closure: passed

Setup timing passed: WNS 0.054 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.054
TNS: None
Violating paths: None
Worst category: unknown
Worst path: open_row_reg[1][0]/Q -> u_request_queue_entries_q_reg[0][wdata][18]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.118 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `rsp_rdata_q_reg[2]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__a22o_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand4_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. unknown (Investigate)
Slack: 0.054 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.12 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_valid_q_reg[3]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.126 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][9]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.126 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][row][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.128 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][col][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.128 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][col][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.131 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][wdata][29]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.131 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][row][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.131 ns
Path group: clk
Startpoint: `open_row_reg[1][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][is_write]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nand3_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2 because it has the best (highest) setup slack among eligible checkpoints (setup WNS = +0.053 ns) while all eligible attempts still show hold violations (most negative hold slack: attempt 2 hold WNS = -0.050 ns vs attempt 1 = -0.056 ns and attempt 3 = -0.014 ns). However, attempt 3’s setup slack is worse (+0.033 ns) than attempt 2, so attempt 2 is preferred since the decision criteria prioritize passing setup over failing setup and then maximize setup slack. All attempts have zero DRC/antenna violations and are within die-area/power limits.

Attempt 1 (preset): hold_violated; WNS -0.041; measurements {'die_area_mm2': 0.0886481456, 'total_power_w': 0.02335774, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.053; measurements {'die_area_mm2': 0.0961415824, 'total_power_w': 0.02329268, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.033; measurements {'die_area_mm2': 0.1051214448, 'total_power_w': 0.02362312, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.054; measurements {'die_area_mm2': 0.0961415824, 'total_power_w': 0.02336603, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair checkpoint: build_GDSII_sa745530_240MHz_02 (attempt 2), because its measured setup WNS is positive (+0.053 ns) while hold is violated (hold WNS = -0.050 ns). Geometry check for this build shows no DRC violations, and power/area are well within hard limits (die area 0.096 mm^2; total power 0.023 W).

Measured evidence motivating repair: Hold fails on multiple near-short paths from txn_wdata[*] (and txn_addr[0]) to the D pins of u_request_queue_entries_q_reg[*][*] flip-flops. In the hold_postroute report, representative violated paths show:
- u_request_queue_entries_q_reg[0][wdata][18]/D: required 0.148 ns, arrival 0.098 ns, slack = -0.050 ns; logic segment includes sky130_fd_sc_hd__a22o_1 (B2 ^ -> X ^) then D of sky130_fd_sc_hd__dfxtp_1.
- Similar violations occur for u_request_queue_entries_q_reg[3][wdata][7]/D and u_request_queue_entries_q_reg[3][wdata][17]/D with slack ~ -0.050 ns / -0.049 ns, again dominated by a22o_1 (B2 ^ -> X ^) delay (~0.099 ns) plus the dfxtp_1 D-pin arc (0.000 ns).

Why this repair type: Setup is already passing with comfortable positive slack (~+0.053 to +0.065 ns on shown setup-critical paths), so we must avoid changes that would reduce setup slack. The most direct and supported legal fix for negative hold is to add delay at the sequential data sinks for the violating D pins. The buffer insertion options provided are specifically for these u_request_queue_entries_q_reg[*]/D pins (which are data endpoints), and buffers are non-inverting—so Boolean functionality at the endpoints is preserved.

Action chosen (smallest evidence-based experiment): Insert a buffer at one of the most clearly violated sink pins, u_request_queue_entries_q_reg[0][wdata][18]/D. This should increase the early (minimum) arrival time at the destination D pin, improving hold slack while minimally affecting long-path setup (since setup uses late arrival with large available slack in the current report). All chosen pins are data D pins (not clock/reset), satisfying the constraint not to buffer clock/reset.

Why alternatives are less suitable:
- Resizing (cell swapping like a22o_1 -> a22o_2/a22o_4): would change combinational gate delays for both early and late cases across many arcs, risking a reduction of setup slack near the +0.05 ns margin. Also, the provided resize options are per-instance and not guaranteed to fix all the multiple replicated hold violations simultaneously.
- Buffering upstream (using resizes only on gate types before the D pins): not available directly as “insert upstream delay” with the given legal buffer insertion interface; inserting buffers at the D sink is the targeted, supported hold-repair mechanism.
- Combining multiple buffer insertions: not used because the first reported attempt already shows many similar -0.05 ns hold failures; doing only one pin is a smaller, more controlled experiment to see the directional effect while preserving setup.

Expected tradeoff to check after execution: Hold slack should improve (expected to move from about -0.050 ns toward/above 0 ns for the targeted endpoints). Setup slack may slightly decrease due to added delay to these paths, so final measures must confirm both setup WNS stays > 0 ns and hold WNS becomes >= 0 ns. Area and power should remain within limits; current power/area are far below limits, but buffer insertion will add some delay/power and must be re-measured.
