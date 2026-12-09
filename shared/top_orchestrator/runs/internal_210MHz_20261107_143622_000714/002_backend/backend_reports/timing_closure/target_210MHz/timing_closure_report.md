# Setup timing closure: passed

Setup timing passed: WNS 0.963 ns at 4.762 ns.

Run: `target_210MHz`

# Timing Closure Recommendation Report

Target: 4.762 ns (210.000 MHz)
WNS: 0.963
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[16]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.963 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[16]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.977 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[20]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.978 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[3]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.982 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[2]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.984 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.987 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.994 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.995 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[22]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a221o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 1.011 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][1][9]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. synthesized memory/flop-array read mux (RTL advisory)
Slack: 1.015 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][1][26]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: Selected attempt 1: all eligible presets have zero DRC/antenna issues and pass setup at 4.7619 ns, but all are hold-violated. Attempt 1 has the worst hold slack among the three (hold WNS about -0.029 ns) yet it preserves the strongest setup slack (setup WNS about +0.971 ns), whereas attempt 2 has lower setup slack (+0.836 ns) with slightly less negative hold (-0.036 ns) and attempt 3 has the lowest setup slack (+0.701 ns) with much better hold (-0.011 ns). Considering the guidance to prefer passing/strong setup evidence first, attempt 1 provides the most favorable setup margin to recover hold afterward. Area and power are within limits for all attempts, with headroom comparable (die area rises from ~0.0519 to ~0.0614 mm²), so the main discriminator is the significantly better setup slack in attempt 1.

Attempt 1 (preset): hold_violated; WNS 0.971; measurements {'die_area_mm2': 0.0519241744, 'total_power_w': 0.01140597, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.836; measurements {'die_area_mm2': 0.056278976, 'total_power_w': 0.01133271, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.701; measurements {'die_area_mm2': 0.0613726112, 'total_power_w': 0.01144393, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.963; measurements {'die_area_mm2': 0.0519241744, 'total_power_w': 0.01146197, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected checkpoint: build_GDSII_sa739435_210MHz_01 (attempt 1). Measured results at target period 4.7619 ns: setup WNS = +0.971 ns (passed), but hold WNS = -0.029 ns (violated). Geometry report shows no DRC violations, and power/area are far below hard limits (die_area ≈ 0.0519 mm^2, total power ≈ 0.0114 W), so the only required fix is hold repair.

Hold failure evidence (early paths): the violated hold checks all originate from the tiny combinational delay of the request data path into u_request_queue_entries_q_reg[*]/D. Example failing paths show:
- u_request_queue_entries_q_reg[1][wdata][5]/D: Required 0.128, Arrival 0.099, Slack -0.029 ns, with the last data arc being g61499__5477 (sky130_fd_sc_hd__a22o_1) then the DFF u_request_queue_entries_q_reg[1][wdata][5] (sky130_fd_sc_hd__dfxtp_1).
- Similar violations with g61374__5107 and g61540__5526 etc., each with g*__B2 ^ -> X ^ implemented by sky130_fd_sc_hd__a22o_1.

Because resizing/inserting delay at the sequential D input increases the hold “required-vs-arrival” margin (it delays the data arrival at the capture flop without changing boolean function), the most focused/legal action is to upsize those a22o_1 cells driving the failed hold endpoints. This should improve (make less negative) hold slack while preserving the already-passing setup margin (setup slack is large: ~0.97 ns WNS), with minimal risk to power/area at this small die size.

Resize actions chosen (small evidence-based experiment, touch only the cells directly identified in the failing hold paths):
- g61499__5477: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2
- g61374__5107: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2
- g61540__5526: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2
- g61536__5477: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2
- g61522__6783: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2
- g61506__2802: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2
- g61355__6417: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2
- g61543__5122: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2
- g61335__6783: sky130_fd_sc_hd__a22o_1 -> sky130_fd_sc_hd__a22o_2

Expected effect: these buffers/resizing-like upsizes add small incremental delay through the B2->X arc into the flop D pins that are currently just barely violating hold (≈ -0.024 to -0.029 ns), while setup paths in the best checkpoint show substantial positive slack (~0.97 ns WNS) so the expected setup degradation should remain safely within passing range. Power/area should remain well under limits but must be re-measured after implementation.
