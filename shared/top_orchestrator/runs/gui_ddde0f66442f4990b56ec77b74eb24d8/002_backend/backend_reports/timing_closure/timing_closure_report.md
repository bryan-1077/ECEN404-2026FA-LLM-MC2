# Setup timing closure: passed

Setup timing passed: WNS 0.164 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.164
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[10]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.164 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.194 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[25]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.194 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[4]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.205 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[29]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.21 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.218 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[27]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.222 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[12]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.227 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[24]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.24 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[20]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.24 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[26]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected checkpoint attempt 2. All three preset attempts have zero DRC and antenna violations and are within die area/power limits, but all three fail hold at the requested period (negative hold slack: attempt1 -0.005 ns, attempt2 -0.029 ns, attempt3 -0.014 ns), so recovery is required. Among the eligible checkpoints, attempt2 has the best setup slack/quality for this period (setup WNS 0.164 ns; better than attempt1 0.021 ns and attempt3 0.218 ns appears higher but its hold is worse than attempt1; however hold is still negative and must be repaired). Considering recoverability from the setup path delays and the magnitude of worst/total negative slack reflected by hold WNS, attempt2’s hold deficit is larger than attempt1 but the setup path slack is significantly stronger than attempt1, giving the timing resizer more “setup headroom” while holding remains the known issue to fix. Attempt1 is much weaker on setup (0.021 ns), making it less favorable overall. Attempt3 has good setup (0.218 ns) but worse hold than attempt1 and still has negative hold slack, with no setup advantage sufficient to offset the hold severity relative to attempt2’s stronger setup headroom for recovery.

Attempt 1 (preset): hold_violated; WNS 0.021; measurements {'die_area_mm2': 0.0537090112, 'total_power_w': 0.01315572, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.164; measurements {'die_area_mm2': 0.0582446112, 'total_power_w': 0.01306529, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.218; measurements {'die_area_mm2': 0.063539064, 'total_power_w': 0.01315012, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.164; measurements {'die_area_mm2': 0.0582446112, 'total_power_w': 0.01312681, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair checkpoint: attempt 2 (build_GDSII_sa743238_240MHz_02). Geometry check shows no DRC violations (“No DRC violations were found”) and die area/power are far below limits in this build: die_area_mm2=0.0582446112 and total_power_w=0.01306529.

Measured timing at the target period (4.1667 ns): setup passes with positive WNS (0.164 ns). Example worst setup path: service_addr_q_reg[0]/Q -> g80749(sky130_fd_sc_hd__and2_1) -> FE_OFC41_n_343(buf_4) -> FE_OFC42_n_343(inv_2) -> g80374(nor2_2) -> g79461(a222oi_1) -> g79084(nand3_1) -> rsp_rdata_q_reg[10]/D has arrival 4.160 ns vs required 4.324 ns (setup slack +0.164 ns). 

Hold fails at post-route with negative hold WNS = -0.029 ns. Multiple VIOLATED hold paths share the same structure: a very short early-data path ends at u_request_queue_entries_q_reg[*]/D with a22o cells (sky130_fd_sc_hd__a22o_1) between the beginpoint and the endpoint.

Primary hold-motivating cells/paths (from hold_postroute.rpt, build_GDSII_sa743238_240MHz_02):
- Path 1: txn_wdata[30] -> g79148__2346 (sky130_fd_sc_hd__a22o_1, B2^->X^) -> u_request_queue_entries_q_reg[0][wdata][30]/D. Arrival Time 0.099 ns, Required Time 0.128 ns, Slack -0.029 ns.
- Path 2: txn_wdata[26] -> g80113__8428 (sky130_fd_sc_hd__a22o_1) -> u_request_queue_entries_q_reg[2][wdata][26]/D. Arrival 0.100, Required 0.129, Slack -0.029 ns.
- Several other VIOLATED holds have the same -0.027 to -0.028 ns slack at different u_request_queue_entries_q_reg[*] endpoints, indicating a systematic “too-fast” early path rather than one isolated net.

Given the provided legal resize options, the most targeted and low-impact way to fix negative hold while preserving already-passing setup is to increase delay in the a22o_1 segment on the hold-critical fan-in logic (sky130_fd_sc_hd__a22o_1). The resize_choices provided allow replacements for each offending a22o instance (g79148__2346, g80113__8428, g80144__3680, g79135__8428, g80126__7482, g80131__2883, g80132__2346, g80121__8246, g79113__8428, g80127__4733), switching them to sky130_fd_sc_hd__a22o_2 or sky130_fd_sc_hd__a22o_4 (in the same Boolean function). This should add hold time at the sequential data sinks without changing the clocking.

Power/area limits are currently well within bounds, so any added buffering/delay from these cell-resizes is expected to remain within the 2W / 4mm^2 constraints, but this must be confirmed after execution.
