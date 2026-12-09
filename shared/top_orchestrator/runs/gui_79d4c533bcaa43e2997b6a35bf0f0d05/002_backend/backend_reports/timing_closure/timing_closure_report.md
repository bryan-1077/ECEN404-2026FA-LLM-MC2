# Setup timing closure: passed

Setup timing passed: WNS 0.304 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.304
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[3]/Q -> rsp_rdata_q_reg[8]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.304 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[8]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.334 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[30]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.367 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[24]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.377 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.399 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[26]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.4 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[13]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.401 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[20]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.403 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[17]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_2, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.405 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.405 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand3_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: Selected attempt 1 is the best among the eligible checkpoints because all three have zero DRC/antenna and are within die area/power limits, but all three fail hold at the 4.1667 ns target (negative hold WNS). Attempt 1 has the largest setup WNS (0.312 ns) versus attempt 3 (0.283 ns) and attempt 2 (0.248 ns). For hold severity, attempt 3 shows the least negative hold WNS (-0.006 ns) compared to attempt 2 (-0.033 ns) and attempt 1 (-0.034 ns), but the selection logic prioritizes passing setup quality over recovering hold when all are failing hold; attempt 1 still has setup slack headroom and represents the best overall tradeoff given comparable (small) negative hold slack magnitudes. Other presets are worse mainly due to lower setup WNS (attempt 2/3) despite similar hold failure.

Attempt 1 (preset): hold_violated; WNS 0.312; measurements {'die_area_mm2': 0.0521331248, 'total_power_w': 0.01293204, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.248; measurements {'die_area_mm2': 0.0564954336, 'total_power_w': 0.01284391, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.283; measurements {'die_area_mm2': 0.0615990784, 'total_power_w': 0.01300293, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.304; measurements {'die_area_mm2': 0.0521331248, 'total_power_w': 0.01300322, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair checkpoint: use source_attempt #1 (build_GDSII_sa743250_240MHz_01) because it has passing setup (WNS=0.312 ns) and the best overall viability under hard limits (die_area=0.0521 mm^2, total_power=0.01293 W). Geometry check shows no DRC violations in this build.

Measured timing in source_attempt #1: Setup passes comfortably on the reported worst paths (example: rsp_rdata_q_reg[8]/D slack = +0.312 ns; rsp_rdata_q_reg[30]/D slack = +0.339 ns). However hold fails with negative worst hold slack (hold_wns_ns = -0.034 ns). The hold violations shown in hold_postroute.rpt are dominated by very small required times (~0.127–0.134 ns) where the data arrives ~0.100–0.107 ns, producing slack around -0.026 to -0.034 ns.

Hold violation evidence and why a targeted fix is likely: the failing hold paths are extremely short and all share the same endpoint structure u_request_queue_entries_q_reg[0][wdata][*]/D, driven through the same cell type sky130_fd_sc_hd__a22o_1 (e.g., Path 1: txn_wdata[2] -> g75972__2346 sky130_fd_sc_hd__a22o_1 (delay=0.100) -> u_request_queue_entries_q_reg[0][wdata][2]/D; Path 2 uses g75978__6417 sky130_fd_sc_hd__a22o_1). Since insertion of delay at the sequential sink is the supported/controlled lever, the legal and minimally invasive option here is to insert a non-inverting buffer on the failing sequential D pins.

Action choice: insert non-inverting buffers at the specific D pins that appear in the hold violations, starting with the most clearly worst shown endpoint: u_request_queue_entries_q_reg[0][wdata][2]/D with slack -0.034 ns. This should increase data arrival time at the sequential endpoint for early (hold) checks while generally preserving setup because the setup slack is large (+0.312 ns on the worst listed setup path). No clock/reset buffering is used.

Hard limits check (from source_attempt #1 measurements): die footprint 0.0521 mm^2 and total power 0.01293 W are far below the limits (<=4 mm^2, <=2 W), so small localized buffer insertion is expected to remain compliant; the executor must re-measure after applying changes.
