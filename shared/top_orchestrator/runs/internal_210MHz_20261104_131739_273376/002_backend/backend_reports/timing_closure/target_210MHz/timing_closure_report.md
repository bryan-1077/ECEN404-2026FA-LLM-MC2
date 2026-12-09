# Setup timing closure: passed

Setup timing passed: WNS 0.050 ns at 4.762 ns.

Run: `target_210MHz`

# Timing Closure Recommendation Report

Target: 4.762 ns (210.000 MHz)
WNS: 0.05
TNS: None
Violating paths: None
Worst category: unknown
Worst path: u_request_queue_entry_q_reg[3][bank][1]/Q_N -> service_wdata_q_reg[23]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.055 ns
Path group: clk
Startpoint: `service_addr_q_reg[3]/Q`
Endpoint: `rsp_rdata_q_reg[7]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__buf_6, sky130_fd_sc_hd__buf_4, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__a22oi_1, sky130_fd_sc_hd__nand4_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. unknown (Investigate)
Slack: 0.05 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[23]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 3. unknown (Investigate)
Slack: 0.076 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[9]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.078 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[6]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.079 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[24]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.083 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[28]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.087 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[11]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.088 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[31]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.088 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[13]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.089 ns
Path group: clk
Startpoint: `u_request_queue_entry_q_reg[3][bank][1]/Q_N`
Endpoint: `service_wdata_q_reg[20]/D`
Dominant cells: sky130_fd_sc_hd__dfxbp_2, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__nand3_1, sky130_fd_sc_hd__nand4_1, sky130_fd_sc_hd__nand3_2, sky130_fd_sc_hd__inv_1, sky130_fd_sc_hd__nand2_1, sky130_fd_sc_hd__nand3b_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 1: All three eligible presets have zero DRC/antenna violations, but none achieve hold at the requested period (negative hold WNS: attempt1 -0.053ns, attempt2 -0.035ns, attempt3 -0.041ns). Setup also fails for attempt2 and attempt3 (negative setup WNS: attempt2 -0.028ns, attempt3 -0.043ns), while attempt1 has positive setup WNS (+0.054ns). Therefore, attempt 1 is the most recoverable: it is the only one with passing (positive) setup slack and has the smallest magnitude hold violation among the failing setups (though attempt2 has slightly better hold WNS, attempt2’s setup is worse). Area/power are within limits for all, with attempt1 also offering the best setup headroom and comparable die-area/power headroom.

Attempt 1 (preset): hold_violated; WNS 0.054; measurements {'die_area_mm2': 0.1538719504, 'total_power_w': 0.03513296, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS -0.028; measurements {'die_area_mm2': 0.1670395792, 'total_power_w': 0.03531334, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS -0.043; measurements {'die_area_mm2': 0.183084968, 'total_power_w': 0.03574717, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.05; measurements {'die_area_mm2': 0.1538719504, 'total_power_w': 0.03519731, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected source build: build_GDSII_sa734463_210MHz_01 (attempt 1) since it is the only eligible checkpoint with measured setup passing (WNS +0.054 ns) and die area/power comfortably within limits (die_area_mm2=0.1539, total_power_w=0.0351).

What’s failing (post-route, measured):
Setup (passed): e.g. Path 1 from u_request_queue_entry_q_reg[3][bank][1]/Q_N to service_wdata_q_reg[23]/D shows Arrival 5.087 ns vs Required 5.140 ns => Setup slack +0.054 ns (same as overall WNS).
Hold (violated): early paths from txn_wdata[*] to u_request_queue_entry_q_reg[*][wdata][*]/D have Arrival ~0.098–0.100 ns vs Required ~0.150–0.152 ns with Hold slack about -0.052 to -0.053 ns. The tightest shown cases are:
- u_request_queue_entry_q_reg[2][wdata][28]/D: Required 0.152 ns, Arrival 0.099 ns => Hold slack -0.053 ns. The endpoint is driven immediately by g184506__1705 (sky130_fd_sc_hd__a22o_1) then the flop D pin.
- Similar negative slack (-0.052 ns) appears for u_request_queue_entry_q_reg[2][wdata][1]/D (driven by g184479__5122) and u_request_queue_entry_q_reg[3][wdata][10]/D (driven by g184371__1881). 

Geometry evidence (source): geom.rpt reports no DRC violations were found, so we focus purely on timing fixes.

Chosen repair strategy: buffer insertion at the sequential data sink side of the failing hold paths (do not buffer clock/reset). Since the hold violations are ~50 ps, a small amount of extra non-inverting delay at the D input path to these flops is the most direct way to raise hold slack while typically preserving setup (additional delay at early-launch/near-flop affects hold primarily; setup will be re-optimized/measured by the executor).

Concrete minimal experiment (legal action): insert a non-inverting buffer on the D pin network feeding the worst hold endpoints listed above. This targets the specific cells in the hold report that are right before the flops (sky130_fd_sc_hd__a22o_1 + D). Adding buffer delay at these sinks should reduce the likelihood of repeated hold violations across neighboring wdata bits because the structure is the same (txn_wdata[*] -> a22o -> flop D).

Area/power expectation: power is very low in the source build (total_power_w=0.0351 W, far below 2 W) and die area is tiny (0.1539 mm²). A few buffer instances should remain within limits, but final area/power must be re-measured after execution.
