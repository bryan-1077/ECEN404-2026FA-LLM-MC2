# Setup timing closure: passed

Setup timing passed: WNS 0.088 ns at 4.348 ns.

Run: `target_230MHz`

# Timing Closure Recommendation Report

Target: 4.348 ns (230.000 MHz)
WNS: 0.088
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[19]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.088 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[19]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or2_1, sky130_fd_sc_hd__clkinv_2, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. wide mux/select tree (RTL advisory)
Slack: 0.095 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_req_valid_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__mux2i_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.11 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[12]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or2_1, sky130_fd_sc_hd__clkinv_2, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.122 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a41oi_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. wide mux/select tree (RTL advisory)
Slack: 0.127 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_entries_reg[3][wdata][10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__mux2i_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.143 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[15]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or2_1, sky130_fd_sc_hd__clkinv_2, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.143 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__a41oi_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. wide mux/select tree (RTL advisory)
Slack: 0.143 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_request_queue_req_valid_q_reg[2]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__mux2i_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a22oi_1
- Consider pipelining or factoring the select tree, or predecoding select signals close to their consumers.
- Review valid/ready behavior before accepting any latency-changing fix.
Human review required for: pipeline insertion, valid/ready protocol changes

### 9. counter/adduction tree (RTL advisory)
Slack: 0.146 ns
Path group: clk
Startpoint: `open_row_reg[0][1]/Q`
Endpoint: `u_tFAW_tracker_act_count_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__mux2i_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2_2
- For $countones/popcount logic, consider incremental counting, a balanced registered reduction tree, or precomputed partial counts.
- Treat any change as a reviewed RTL proposal because it may alter state update timing.
Human review required for: pipeline insertion, response latency changes

### 10. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.15 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[13]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2b_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__inv_4, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: All eligible presets (1-3) have no DRC/antenna violations and are within die-area/power limits. However, none can be considered timing-safe because hold is violated in every case (negative hold WNS), which must be repaired before final success. Setup behaves best in attempt 2 (setup WNS +0.088 ns) with hold WNS only slightly worse than attempt 3: attempt 3 has setup WNS +0.072 ns and hold WNS -0.020 ns, while attempt 1 has worse setup WNS -0.009 ns and significantly worse hold WNS -0.046 ns. Between attempts 2 and 3, attempt 2 has clearly better setup slack and attempt 3 only marginally improves hold slack; both remain hold-failing, so we prioritize the better setup starting point while still selecting a checkpoint with relatively better hold severity than attempt 1. Attempts 1 is avoided due to both failing setup (negative WNS) and much more negative hold.

Attempt 1 (preset): hold_violated; WNS -0.009; measurements {'die_area_mm2': 0.0887801472, 'total_power_w': 0.02234814, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.088; measurements {'die_area_mm2': 0.0962835936, 'total_power_w': 0.02243715, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.072; measurements {'die_area_mm2': 0.105269712, 'total_power_w': 0.02254524, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.088; measurements {'die_area_mm2': 0.0962835936, 'total_power_w': 0.02251061, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected source build: attempt 2 (build_GDSII_sa742806_230MHz_02) because it is the best measured eligible checkpoint: setup passed (WNS=+0.088 ns) with total power 0.02243715 W and die area 0.0962835936 mm^2 (both well under limits), while hold is the only failing check (hold WNS=-0.023 ns).

Measured evidence (from this same build):
- Setup (passed): Worst paths shown include rsp_rdata_q_reg[19]/D from service_addr_q_reg[0]/Q with setup slack +0.088 ns and u_request_queue_req_valid_q_reg[1]/D from open_row_reg[0][1]/Q with setup slack +0.099 ns.
- Hold (violated): Multiple early hold paths to u_request_queue_entries_reg[*][wdata][*]/D have identical magnitude failures. Example Path 1: required 0.121 ns vs arrival 0.098 ns giving slack -0.023 ns (sky130_fd_sc_hd__a22o_1 delay 0.098 in the tiny hold path, then endpoint D flop). Other listed hold failures are also -0.023 ns or -0.021 ns, indicating the hold issue is driven by very short data paths that are only a single combinational stage away from the destination D flops.

Repair approach chosen: hold repair via inserting non-inverting buffers at the sequential data sinks for the violating hold endpoints. This is the most direct supported action because the allowed resize choices are for logic instances listed in resize_choices, but the hold failures are specifically reported at endpoints u_request_queue_entries_reg[*][wdata][*]/D with the immediate combinational cells g106156__8428 / g106034__1705 / g106076__1617 / g106115__6161 / etc. Although those combinational instances do appear in resize_choices (as FE/other gate instance names), inserting a buffer at the D pin guarantees extra delay at the sink without relying on which upstream cell is most correct to swap. It also tends to preserve setup slack better than aggressive upsizing on the already-setup-passing long paths.

Concrete failing locations motivating the action:
- Hold Path 1: u_request_queue_entries_reg[3][wdata][10]/D is violated by -0.023 ns with immediate preceding cell sky130_fd_sc_hd__a22o_1 (instance g106156__8428).
- Hold Path 2: u_request_queue_entries_reg[0][wdata][16]/D violated by -0.023 ns with immediate preceding cell sky130_fd_sc_hd__a22o_1 (instance g106034__1705).
- Additional violated endpoints include u_request_queue_entries_reg[1][wdata][5]/D, u_request_queue_entries_reg[2][wdata][6]/D, u_request_queue_entries_reg[0][wdata][6]/D, u_request_queue_entries_reg[1][wdata][10]/D, etc., all with the same overall slack deficit (~-0.02 to -0.023 ns).

Power/area are currently far below limits (area 0.0963 mm^2, power 0.0224 W), so a small number of buffer insertions should remain safe; however, setup/hold must be re-measured after the executor performs the legalize/reroute/opt.

Why alternatives are less suitable:
- Resizing (cells): likely impacts the same tiny hold paths, but each swap would change combinational delay in a less targeted way; given the many similarly failing endpoints and the presence of different immediate gate instances (a22o_1 variants), a few resizes may not cover all violating sinks and could accidentally reduce delay on the hold-critical arcs while adding unnecessary delay elsewhere, risking setup erosion.
- Buffer insertion at clock/reset: not allowed by policy here (and evidence indicates hold is at data-to-data short paths, not clocking).
- Buffer insertion at other non-endpoint pins: would be less direct than buffering the D endpoints specifically called out as violating hold.

Expected tradeoff to check after execution: hold should improve (less negative slack, ideally positive) due to extra sink delay; setup slack may slightly reduce on paths feeding those registers, but the current worst setup slack is +0.088 to +0.099 ns, giving some headroom. Area and power should rise slightly from added buffers but are currently far under the hard limits, so the design should remain compliant if insertions are minimal.
