# Setup timing closure: passed

Setup timing passed: WNS 0.623 ns at 4.762 ns.

Run: `target_210MHz`

# Timing Closure Recommendation Report

Target: 4.762 ns (210.000 MHz)
WNS: 0.623
TNS: None
Violating paths: None
Worst category: unknown
Worst path: service_cycles_left_q_reg[0]/Q -> rsp_rdata_q_reg[18]/D

## Ranked Recommendations

### 1. unknown (Investigate)
Slack: 0.623 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 2. unknown (Investigate)
Slack: 0.631 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.648 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[4]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.656 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[24]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.656 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.662 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[30]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.665 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.674 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[9]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.705 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[19]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.705 ns
Path group: clk
Startpoint: `service_cycles_left_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__nor3_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a221oi_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: Selected attempt 2. All three eligible presets have 0 DRC and 0 antenna violations, but all fail hold at the requested ~4.762ns period. Attempt 2 has the best setup timing (highest setup WNS ~+0.624ns) while keeping area/power within limits (0.05606 mm^2, 0.01089 W). Its hold is only mildly negative (hold WNS ~-0.031ns) across many similar short paths (e.g., slack around -0.030 to -0.031), suggesting the hold issue is small and plausibly recoverable. Compared to attempt 1, attempt 2 improves setup WNS (0.624 vs 0.2) with essentially comparable small negative hold (−0.031 vs −0.038). Compared to attempt 3, attempt 2 has better setup WNS (0.624 vs 0.458) and slightly better hold (−0.031 vs −0.011 but overall attempt 3 also shows more widespread very tight/negative hold instances; the evidence given still indicates hold violation). Therefore attempt 2 offers the strongest setup headroom while maintaining small, repairable hold negativity.

Attempt 1 (preset): hold_violated; WNS 0.2; measurements {'die_area_mm2': 0.0518196992, 'total_power_w': 0.01098782, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.624; measurements {'die_area_mm2': 0.0560625184, 'total_power_w': 0.01088588, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.458; measurements {'die_area_mm2': 0.061146144, 'total_power_w': 0.01116048, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.623; measurements {'die_area_mm2': 0.0560625184, 'total_power_w': 0.01094248, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair target is the best measured eligible checkpoint: attempt 2 / build_GDSII_sa739397_210MHz_02 (setup passed with WNS=+0.624 ns; die area=0.0561 mm^2; total power=0.01089 W; DRC clean). Geometry evidence shows no DRC violations.

Measured problem is hold-only violation across multiple request-queue register data inputs. In hold_postroute.rpt, several VIOLATED hold checks show the same structure: beginpoint txn_wdata[*] ^ to endpoint u_request_queue_entries_q_reg[*][wdata][*]/D (^), with Required Time ~0.131 ns, Arrival Time ~0.099–0.101 ns, producing Slack Time ~-0.031 ns for Path 1/2/3/4 and additional paths around -0.030 ns. The data path includes a single gate at the start (e.g. g46011__6131 / g45809__6131 / g45814__5107 etc.) using cell sky130_fd_sc_hd__a22o_1 with delay ~0.099–0.101 ns before the destination D of the dfxtp_1 register.

Because these are very short hold arcs (required ~0.131 ns, arrival just ~0.100 ns) and setup is already healthy (+0.624 ns on unrelated rsp_rdata_q_reg[*] paths), the safest/legal way to fix negative hold while preserving setup is to add hold buffering delay at the sequential data sinks on the failing endpoints (the u_request_queue_entries_q_reg[*][wdata][*]/D pins). We will insert a non-inverting buffer (from buffer_choices) on at least one of the most clearly reported violating endpoints to create extra effective delay at the sequential D, lifting hold slack without touching clock/reset pins.

Specifically, we target the most explicitly detailed hold failure: Path 1 with endpoint u_request_queue_entries_q_reg[3][wdata][19]/D (^), driven by txn_wdata[19] and passing through sky130_fd_sc_hd__a22o_1 (cell delay shown as 0.099 ns). We insert a buffer on that endpoint pin using the eligible buffer choices for u_request_queue_entries_q_reg[3][wdata][19]/D (from sky130_fd_sc_hd__dfxtp_1 to one of sky130_fd_sc_hd__buf_*).
