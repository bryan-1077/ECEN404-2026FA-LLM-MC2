# Setup timing closure: passed

Setup timing passed: WNS 0.006 ns at 4.762 ns.

Run: `target_210MHz`

# Timing Closure Recommendation Report

Target: 4.762 ns (210.000 MHz)
WNS: 0.006
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[3]/Q -> rsp_rdata_q_reg[1]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.006 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__and2b_4, sky130_fd_sc_hd__buf_6, sky130_fd_sc_hd__a22o_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__nand4_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.037 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][7][22]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_4, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.037 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][7][21]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_4, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 4. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.038 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][7][23]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_4, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 5. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.038 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[3]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__and2b_4, sky130_fd_sc_hd__clkbuf_4, sky130_fd_sc_hd__a22o_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__nand4_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 6. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.04 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][7][28]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_4, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__a22o_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 7. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.055 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][7][12]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_4, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__o2bb2ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 8. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.055 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][7][14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_4, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__o2bb2ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 9. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.058 ns
Path group: clk
Startpoint: `service_pending_q_reg/Q`
Endpoint: `bank_mem_reg[0][7][18]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_4, sky130_fd_sc_hd__clkbuf_1, sky130_fd_sc_hd__o2bb2ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 10. unknown (Investigate)
Slack: 0.059 ns
Path group: clk
Startpoint: `open_row_reg[3][0]/Q_N`
Endpoint: `service_wdata_q_reg[1]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__o22ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand4_2, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__o21ai_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: All three eligible presets have zero DRC/antenna violations but none have valid hold at the 4.7619 ns period (negative hold WNS). Attempt 1 has the least negative setup slack (-0.005 ns vs -0.037 ns in attempt 2 and -0.075 ns in attempt 3), indicating it is closer on the setup side and is generally more recoverable via setup-path delay tuning. Attempt 2 shows worse setup slack than attempt 1, and attempt 3 is worst on setup. For hold, attempt 1’s most negative paths are around -0.054 to -0.053 ns (hold WNS -0.054), compared to attempt 2 with hold WNS -0.061 and attempt 3 with hold WNS -0.034. However, because the eligibility rule requires a repair of negative hold before final success and the comparison is dominated by setup recoverability/headroom, attempt 1 remains the best starting checkpoint among the failing ones. Area/power are within limits for all attempts, so they do not change the ranking.

Attempt 1 (preset): hold_violated; WNS -0.005; measurements {'die_area_mm2': 0.1533333088, 'total_power_w': 0.03449737, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS -0.037; measurements {'die_area_mm2': 0.1666654704, 'total_power_w': 0.03452997, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.075; measurements {'die_area_mm2': 0.1823017168, 'total_power_w': 0.0349763, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.006; measurements {'die_area_mm2': 0.1533333088, 'total_power_w': 0.03456729, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected repair attempt/build: use the best eligible checkpoint build_GDSII_sa736101_210MHz_01. Measured postroute results there show setup WNS = -0.005 ns (violating) on multiple bank_mem_reg endpoints (e.g., bank_mem_reg[0][3][12]/D path has arrival 5.063 ns vs required 5.058 ns after +0.094 setup, 0.100 uncertainty, and 4.762 phase shift). The critical setup chain (Path 1) includes several gates and ends with FE_OFC143_n_1449 (sky130_fd_sc_hd__clkbuf_1, delay 0.644 ns, arrival 4.754 ns) and then g159570 (sky130_fd_sc_hd__o2bb2ai_1, delay 0.309 ns) feeding bank_mem_reg[0][3][12] (D).

Hold is also violated at this same checkpoint: hold WNS = -0.054 ns with the worst shown paths targeting u_request_queue_entries_q_reg[*]/D. For example, Path 1 shows txn_addr[2] -> g155576__7410 (sky130_fd_sc_hd__a22o_1 delay 0.101 ns) -> u_request_queue_entries_q_reg[0][row][0]/D (dfxtp_2) with slack -0.054 ns. Similar violations cluster around g155573__2883, g155699__1617, g155631__1666, etc., where the cell sky130_fd_sc_hd__a22o_1 immediately follows the txn_* beginpoint and the endpoint D is a dfxtp_* flop (arrival ~0.099–0.104 ns vs required ~0.152–0.156 ns). Since hold failures are at sequential data sinks, the most appropriate supported legal change is to insert non-inverting buffers on the D paths of the failing request-queue flops (without touching clock/reset).

Power and area are comfortably within hard limits at this checkpoint: die_area_mm2 = 0.1533333088 and total power = 0.03449737 W (<< 2 W), so the added buffering must still be validated after execution, but we have substantial budget.

Therefore, the plan is a minimal, evidence-based hold repair first: insert a non-inverting buffer on one of the worst violating request-queue D sinks (u_request_queue_entries_q_reg[0][row][0]/D). This targets the segment responsible for near-zero hold slack, aiming to increase early arrival delay at the endpoint enough to remove negative hold slack while preserving the already-slightly-negative setup slack (setup criticality is dominated by a different bank_mem_reg combinational path). Resizes are not used here because the hold-violating gates are not provided as legal resize targets in resize_choices for these g15557x/g15569x a22o instances; buffer insertion is explicitly allowed via buffer_choices at u_request_queue_entries_q_reg[*]/D pins.

