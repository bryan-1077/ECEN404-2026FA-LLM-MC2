# Setup timing closure: passed

Setup timing passed: WNS 0.050 ns at 4.348 ns.

Run: `target_230MHz`

# Timing Closure Recommendation Report

Target: 4.348 ns (230.000 MHz)
WNS: 0.05
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[11]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.05 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_4, sky130_fd_sc_hd__and2b_4, sky130_fd_sc_hd__buf_6, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__buf_2, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand2_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.054 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `rsp_rdata_q_reg[4]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_4, sky130_fd_sc_hd__and2b_4, sky130_fd_sc_hd__buf_6, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand4_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.058 ns
Path group: clk
Startpoint: `service_addr_q_reg[1]/Q`
Endpoint: `bank_mem_reg[3][8][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_4, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_6, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__inv_6, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_2, sky130_fd_sc_hd__and2b_2
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. unknown (Investigate)
Slack: 0.051 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[1][bank][1]/Q`
Endpoint: `service_addr_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.052 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[1][bank][1]/Q`
Endpoint: `u_request_queue_valid_q_reg[0]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.057 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[1][bank][1]/Q`
Endpoint: `service_is_write_q_reg/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.063 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[1][bank][1]/Q`
Endpoint: `service_wdata_q_reg[23]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.063 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[1][bank][1]/Q`
Endpoint: `service_wdata_q_reg[10]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.063 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[1][bank][1]/Q`
Endpoint: `service_wdata_q_reg[13]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.064 ns
Path group: clk
Startpoint: `u_request_queue_entries_reg[1][bank][1]/Q`
Endpoint: `service_wdata_q_reg[14]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__inv_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. Both eligible presets (2 and 3) have 0 DRC/0 antenna and meet the area/power limits, but neither has passed hold at the target period. Attempt 2 has small worst setup slack (WNS = -0.021 ns) and relatively less negative hold slack than attempt 3 (hold WNS -0.036 ns vs -0.052 ns). Attempt 3, while having positive setup WNS (0.010 ns), has worse hold negativity, making recovery less favorable. Attempt 1 is worse because it has antenna violations and fails both setup and hold.

Attempt 1 (preset): physical_verification_failed; WNS None; measurements {}

Attempt 2 (preset): hold_violated; WNS -0.021; measurements {'die_area_mm2': 0.1668525248, 'total_power_w': 0.03873224, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.01; measurements {'die_area_mm2': 0.1826933424, 'total_power_w': 0.03911985, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.05; measurements {'die_area_mm2': 0.1668525248, 'total_power_w': 0.03880128, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair focus on build_GDSII_sa741296_230MHz_02 (attempt 2) as the best measured eligible checkpoint (no DRC/antenna issues; die area 0.1669 mm^2 and power 0.0387 W are well within the hard limits).

Measured status in source_build:
- Setup (timing_postroute.rpt): WNS = -0.021 ns on Path 1 (Setup VIOLATED) from beginpoint service_addr_q_reg[1]/Q through a long combinational chain to rsp_rdata_q_reg[9]/D. The critical segment showing the largest single-step delay is g186584__6260 (sky130_fd_sc_hd__a22oi_1) with delay 1.281 ns and arrival time 4.462 ns, pushing the endpoint arrival to 4.592 ns vs required 4.571 ns.
- Hold (hold_postroute.rpt): multiple Hold VIOLATED paths with worst slack around -0.036 ns (hold_wns_ns = -0.036). Representative Path 1 is from txn_bank[0] to u_request_queue_entries_reg[0][bank][0]/D with only two logic elements shown: g186640__6260 (sky130_fd_sc_hd__a22o_1) delay 0.100 ns then the receiving flop, resulting in Required 0.137 ns vs Arrival 0.100 ns (Slack -0.036 ns).

Repair decision rationale:
- The hold failures are extremely localized (txn_* → g186*__7482/g186*__6260 (sky130_fd_sc_hd__a22o_1) → D of an early flop). To fix negative hold without relying on setup gains, the most targeted/legal lever available from the provided options is to re-time/balance the data path delay at these a22o instances by upsizing them to faster alternatives from resize_choices. This should increase effective combinational delay at the hold-sensitive arc, improving early capture while only modestly affecting setup (setup is currently only -0.021 ns worst).
- Therefore, I select the specific offending hold arc driver cells that appear repeatedly in the hold report: g186640__6260, g186683__7482, g186616__6783, g186605__2346, g186609__5477, g186724__6260, g186612__6260, g186613__4319, g186733__5122. All have resize_choices only allowing switching between sky130_fd_sc_hd__a22o_1 and the higher-drive variants sky130_fd_sc_hd__a22o_2 or sky130_fd_sc_hd__a22o_4 (Boolean function preserved).

Actions chosen (smallest evidence-based set):
- Upsize only the most frequently listed/representative early hold driver cells first: g186640__6260 and g186683__7482. These are explicitly shown as the g186*__a22o_1 cells in Hold Paths 1 and 2 with the same 0.100 ns combinational delay and the worst slack values (-0.036/-0.034). This minimizes risk to setup while directly addressing the hold-critical logic.

Expected tradeoffs to be verified after execution:
- Setup: may slightly degrade (upsizing increases cell delay/cap), but setup slack is only -0.021 ns and the failing setup path’s dominant delay element for setup (a22oi_1 and later gates) is different from a22o_1 used in hold paths.
- Hold: should improve (less negative slack) since the early paths will accrue additional delay at the data sink-side combinational driver of those regs.
- Area/power: should increase slightly due to larger cells, but current die area (0.1669 mm^2) and power (0.0387 W) are far below limits, leaving headroom for small local upsizing.
