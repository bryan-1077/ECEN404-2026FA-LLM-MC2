# Setup timing closure: passed

Setup timing passed: WNS 0.007 ns at 4.545 ns.

Run: `target_220MHz`

# Timing Closure Recommendation Report

Target: 4.545 ns (220.000 MHz)
WNS: 0.007
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[7]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.007 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a221oi_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.028 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[2][4][25]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or3b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.032 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[2][4][23]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or3b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.033 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[2][4][6]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or3b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__o2bb2ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.033 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[2][4][27]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or3b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.035 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[2][4][4]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or3b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__o2bb2ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.035 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[2][4][31]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or3b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.036 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[2][4][21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or3b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.036 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[2][4][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__or3b_1, sky130_fd_sc_hd__nor3b_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__clkbuf_2, sky130_fd_sc_hd__o2bb2ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. unknown (Investigate)
Slack: 0.029 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][bank][0]/Q`
Endpoint: `u_request_queue_valid_q_reg[2]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand2_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__a21oi_2
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. Both eligible presets (2 and 3) have 0 DRC and 0 antenna violations but both fail hold at the requested period and therefore need recovery before final success (negative hold slack). Attempt 2 has slightly better setup situation than attempt 3 (setup WNS -0.001 ns vs -0.016 ns) and much better hold magnitude (worst/near worst negative slack about -0.056 ns vs -0.029 ns?—however attempt 3’s hold WNS is -0.029 ns, i.e., less negative, but its setup is worse). Since the guidelines prioritize passing setup over failing setup when choosing among eligible options, and attempt 2 is closer to setup closure while also meeting area/power limits in-context, attempt 2 is the better checkpoint to hand off for timing-agent legal cell-resize recovery. Attempt 1 is ineligible due to remaining geometry spacing DRC violations and violated setup (setup slack -0.011 ns) plus violated hold (-0.075 ns).

Attempt 1 (preset): physical_verification_failed; WNS None; measurements {}

Attempt 2 (preset): hold_violated; WNS -0.001; measurements {'die_area_mm2': 0.1672266336, 'total_power_w': 0.03725942, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.016; measurements {'die_area_mm2': 0.183084968, 'total_power_w': 0.03778308, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.007; measurements {'die_area_mm2': 0.1672266336, 'total_power_w': 0.03733855, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair checkpoint: attempt 2 (build_GDSII_sa740353_220MHz_02), since it is the only DRC-clean eligible source for timing recovery (geom: no DRC violations) and has near-closed setup while hold is strongly violated.

Measured results at the selected source attempt 2:
- Setup (timing_postroute.rpt): worst path is Path 1 with Slack Time = -0.001 ns (VIOLATED). The critical segment shows a long combinational chain from service_addr_q_reg[2]/Q through cells including sky130_fd_sc_hd__or2_4, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__a21oi_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__a22oi_1, and sky130_fd_sc_hd__nand2_1 into rsp_rdata_q_reg[5]/D (dfxtp_1). This indicates the only setup failure is extremely small (-1ps level), concentrated around that OR/BUF/MUX-like logic feeding rsp_rdata_q_reg[5].
- Hold (hold_postroute.rpt): multiple VIOLATED hold paths with worst Slack Time around -0.056 ns (e.g., Path 1: u_request_queue_entries_q_reg[3][wdata][30]/D with Arrival=0.097 vs Required=0.153). These hold violators are dominated by a very short early path consisting of a single logic stage (sky130_fd_sc_hd__a22o_1, instance g182766__1617 / g182849__5526 / g182742__8246 / etc.) feeding u_request_queue_entries_q_reg[*]/D (dfxtp_1). The repeated pattern across many wdata/col indices strongly suggests the same “too-fast” combinational cell family is driving the hold violation cluster.
- Geometry evidence (geom.rpt): “No DRC violations were found”.
- Limits: die_area_mm2 = 0.1672266336 (<< 4mm^2 limit) and total_power_w = 0.03725942 (<< 2W limit), so we can afford small ECOs without risking limits.

Chosen repair strategy (legal ECO type under provided options):
- We will first repair the dominant hold cluster by inserting non-inverting buffers on the violating sequential data sinks of u_request_queue_entries_q_reg[*]/D, which directly increases delay at the endpoints and should convert the worst hold slacks from negative toward positive.
- We must preserve setup, and since the setup failure magnitude is tiny (-0.001 ns) while hold failures are much larger (-0.056 ns), the lowest-impact approach is to buffer only the specific endpoint(s) that correspond to the worst measured hold slack rather than broad buffering.

Therefore, start with the worst hold endpoint from the report excerpt:
- Path 1 hold violation at u_request_queue_entries_q_reg[3][wdata][30]/D (slack = -0.056 ns), with the immediate upstream cell g182766__1617 (sky130_fd_sc_hd__a22o_1). We will insert a single non-inverting buffer on this endpoint pin: u_request_queue_entries_q_reg[3][wdata][30]/D.

Action bounds:
- No clock/reset buffering will be done (per rules).
- No resizing is selected because the hold cluster is endpoint-dominant and resizing can both help hold and potentially harm setup across a wider fanout. Endpoint buffering is more targeted.

