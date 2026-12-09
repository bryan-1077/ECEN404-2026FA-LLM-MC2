# Setup timing closure: passed

Setup timing passed: WNS 0.009 ns at 4.167 ns.

Run: `target_240MHz`

# Timing Closure Recommendation Report

Target: 4.167 ns (240.000 MHz)
WNS: 0.009
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[2]/Q -> rsp_rdata_q_reg[7]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.009 ns
Path group: clk
Startpoint: `service_addr_q_reg[2]/Q`
Endpoint: `rsp_rdata_q_reg[7]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__or2_4, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a222oi_1, sky130_fd_sc_hd__nand2_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. unknown (Investigate)
Slack: 0.029 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][5]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.033 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][9]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.036 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][6]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.038 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][23]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.038 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][16]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.039 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][13]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.039 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][2]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.039 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][18]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.04 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[2][bank][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][bank][1]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: Selected attempt 1 because it is the best among the eligible presets: all three have 0 DRC and 0 antenna violations but all fail hold at the requested period. Attempt 1 has the least-negative hold slack (hold WNS -0.052 ns) compared to attempt 2 (-0.070 ns) and attempt 3 (-0.035 ns), and it also has passing setup slack (setup WNS +0.003 ns) while attempt 2 and 3 have setup violations (setup WNS -0.005 ns and -0.047 ns). Area/power are within limits for all; attempt 1 has slightly more favorable headroom than the others. Other presets are worse primarily due to failing setup (attempts 2 and 3) and/or more negative hold (attempt 2).

Attempt 1 (preset): hold_violated; WNS 0.003; measurements {'die_area_mm2': 0.1538719504, 'total_power_w': 0.04077451, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS -0.005; measurements {'die_area_mm2': 0.1670395792, 'total_power_w': 0.04068824, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.047; measurements {'die_area_mm2': 0.1828891552, 'total_power_w': 0.04112926, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.009; measurements {'die_area_mm2': 0.1538719504, 'total_power_w': 0.04084347, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected source checkpoint: attempt/build_GDSII_sa745935_240MHz_01 (setup passed; hold violated). Geometry evidence: geom.rpt reports “No DRC violations were found”. Die area = 0.1538719504 mm^2 and total postroute power = 0.04077451 W, both well within hard limits.

Measured timing (postroute):
- Setup: worst shown slack is +0.003 ns (e.g., Path 1 to rsp_rdata_q_reg[12]/D from service_addr_q_reg[0]/Q) and other listed paths are positive (e.g., +0.006, +0.017, +0.029). So setup is passing with small positive margin.
- Hold: multiple VIOLATED hold checks with hold slack around -0.052 ns. The worst/first two reported are:
  - u_request_queue_entries_q_reg[2][wdata][9]/D: Required 0.152 ns, Arrival 0.100 ns ⇒ Slack -0.052 ns. The path delay is dominated by g184114__2883 (sky130_fd_sc_hd__a22o_1) with Delay 0.100 ns, then the destination flop (dfxtp_1) at 0.000 ns.
  - u_request_queue_entries_q_reg[2][wdata][14]/D: same numbers/slack -0.052 ns with g184119__5477 (sky130_fd_sc_hd__a22o_1) Delay 0.100 ns.

Repair approach: because these hold violations are coming from very short paths (only a single gate shown between the launching data and the receiving D pin), the most targeted legal change is to add incremental delay at the sequential data sinks (D pins) using non-inverting buffers. This increases data arrival at the receiving flop’s D, improving hold slack, while typically preserving setup (and especially since setup already has only ~3ps margin, we keep changes minimal: insert the smallest legal buffer option once per representative failing sink cell).

Chosen small evidence-based experiment: insert a non-inverting buffer on the D pin of u_request_queue_entries_q_reg[2][wdata][9] first (the first worst path), using an allowed buffer choice that can increase sink delay. The same pattern repeats for wdata[14] and others, but we start with the most critical/lowest slack instance to avoid repeating previously failed global resize strategies.

Power/area expectations: buffer insertion increases cell count slightly and therefore may increase switching/internal power marginally; however the design is currently at only 0.0408 W, so there is substantial power headroom before the 2 W limit. Die area is also far below the 4 mm^2 limit, but must be rechecked after the executor re-places/reroutes.

