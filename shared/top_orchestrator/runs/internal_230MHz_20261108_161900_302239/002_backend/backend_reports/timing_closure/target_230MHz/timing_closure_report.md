# Setup timing closure: passed

Setup timing passed: WNS 0.026 ns at 4.348 ns.

Run: `target_230MHz`

# Timing Closure Recommendation Report

Target: 4.348 ns (230.000 MHz)
WNS: 0.026
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[3]/Q -> rsp_rdata_q_reg[28]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.026 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[28]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand2_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.06 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand2_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.068 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand2_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.068 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand2_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. unknown (Investigate)
Slack: 0.058 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[23]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_0, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.062 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][27]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_4, sky130_fd_sc_hd__a21o_4, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.063 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][wdata][27]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_4, sky130_fd_sc_hd__a21o_4, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.075 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[1][wdata][16]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_4, sky130_fd_sc_hd__a21o_4, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.076 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `rsp_rdata_q_reg[11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__or2_0, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.078 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[3][bank][0]/Q`
Endpoint: `u_request_queue_entries_q_reg[3][wdata][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_2, sky130_fd_sc_hd__nor2b_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__o21a_4, sky130_fd_sc_hd__nand2_4, sky130_fd_sc_hd__a21o_4, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: All three eligible presets meet DRC=0 and antenna=0 and are within die-area/power limits, but none pass hold at the target period. Attempt 1 has setup WNS +0.057 ns yet hold WNS -0.062 ns (many paths around -0.062). Attempt 2 improves setup WNS to +0.003 ns but still has hold WNS -0.038 ns (hold violation persists, though less negative than attempt 1). Attempt 3 shows the worst setup WNS (-0.012 ns) and hold WNS -0.017 ns (least-negative hold among the three), but because setup is failing and hold evidence is still negative (and therefore not eligible as a “pass”), attempt 3 is not preferred over a preset that preserves setup. Between attempts 1 and 2, attempt 1 gives a clearly positive setup margin (+0.057 ns) while attempt 2’s setup margin is essentially zero (+0.003 ns). Although attempt 2 has better (less negative) hold slack than attempt 1, the selection prefers preserving setup and choosing the highest available setup slack when both violate hold. Net: attempt 1 offers the best setup robustness while remaining reparable on hold slack (even though hold is the blocker).

Attempt 1 (preset): hold_violated; WNS 0.057; measurements {'die_area_mm2': 0.153512856, 'total_power_w': 0.0386251, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.003; measurements {'die_area_mm2': 0.1668525248, 'total_power_w': 0.03884566, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.012; measurements {'die_area_mm2': 0.1826933424, 'total_power_w': 0.03929356, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.026; measurements {'die_area_mm2': 0.153512856, 'total_power_w': 0.03869599, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair source: build_GDSII_sa740699_230MHz_01 (attempt 1). Evidence: geometry DRC clean (“No DRC violations were found”), and post-route setup passes with positive WNS=+0.057 ns while hold fails with hold WNS=-0.062 ns. Power and die-area are comfortably within hard limits (die_area_mm2=0.1535, total_power_w=0.0386 < 2W).

Setup (passes, for preservation): The best shown setup path (Path 1) ends at rsp_rdata_q_reg[23]/D with slack +0.057 ns. Path 2/3/10 are also comfortably positive (~+0.066 to +0.083 ns). Thus, we must avoid any changes that could reduce setup margin below 0 while we repair hold.

Hold (fails, primary target): The hold_postroute.rpt shows multiple violated hold paths with the same worst slack pattern around -0.062 ns. For example, Path 1 is a VIOLATED hold check to u_request_queue_entries_q_reg[2][wdata][22]/D: beginpoint txn_wdata[22] arrives at 0.103 ns, required is 0.165 ns, giving Slack = -0.062 ns. The data-sink structure is repeated across many wdata bits/regs (e.g., txn_wdata[3] into u_request_queue_entries_q_reg[2][wdata][3]/D; txn_wdata[13] into u_request_queue_entries_q_reg[1][wdata][13]/D), and the combinational logic right before each D is a fixed cell instance sky130_fd_sc_hd__a22o_1 feeding the D pin of sky130_fd_sc_hd__dfxtp_1.

Repair approach chosen (resize): The hold violations are concentrated at the inputs to u_request_queue_entries_q_reg[*][wdata][*]/D through sky130_fd_sc_hd__a22o_1 (instance names like g184192__5122, g184174__9945, g184057__5115, g184055__6131, g184145__9315, g184053__8246, g184123__6417, g184127__6260, etc.). The fastest/legal knob available in the provided resize_choices is to upsize/replace those a22o_1 instances to a22o_2 or a22o_4 (allowed replacements) to increase the effective path delay into the sequential D pin and thereby improve early/hold timing.

Concrete candidate cell(s) selected from hold evidence: Because the hold slack is worst at exactly -0.062 ns with a22o_1 as the last combinational stage before each failing u_request_queue_entries_q_reg D, we start with a minimal, evidence-based experiment on one representative failing sink: g184192__5122 (from_cell sky130_fd_sc_hd__a22o_1). We will switch it to the next stronger option sky130_fd_sc_hd__a22o_4 to maximize hold improvement per attempt, while monitoring setup impact (since these are internal reg-to-reg paths affecting early behavior around the same logic style). All resizing preserves Boolean function by definition of the legal replacement set for that instance.

Constraints / limits check: This resize does not inherently violate die-area or power constraints; however, after execution we must re-measure area and power to confirm they remain within die_area_mm2<=4 and total_power_w<=2.0W, and we must confirm setup still passes (WNS>=0) in the new timing reports.
