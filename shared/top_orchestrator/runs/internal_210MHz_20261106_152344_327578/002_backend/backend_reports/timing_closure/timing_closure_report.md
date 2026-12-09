# Setup timing closure: passed

Setup timing passed: WNS 0.051 ns at 4.762 ns.

Run: `target_210MHz`

# Timing Closure Recommendation Report

Target: 4.762 ns (210.000 MHz)
WNS: 0.051
TNS: None
Violating paths: None
Worst category: synthesized memory/flop-array read mux
Worst path: service_addr_q_reg[0]/Q -> rsp_rdata_q_reg[14]/D

## Ranked Recommendations

### 1. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.051 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkinv_2, sky130_fd_sc_hd__a22o_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 2. synthesized memory/flop-array read mux (RTL advisory)
Slack: 0.08 ns
Path group: clk
Startpoint: `service_addr_q_reg[0]/Q`
Endpoint: `rsp_rdata_q_reg[20]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__clkinv_1, sky130_fd_sc_hd__and2_4, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__clkinv_2, sky130_fd_sc_hd__a22o_1, sky130_fd_sc_hd__a221oi_1, sky130_fd_sc_hd__o22ai_1
- Consider registering the memory read address or read data and documenting the added response latency.
- If this is a flop-array standing in for memory, consider replacing it with a proper SRAM/register-file implementation or banking the read path.
- Keep any patch as a human-reviewed RTL proposal because it can change read latency and memory semantics.
Human review required for: pipeline insertion, response latency changes, memory read/write semantic changes

### 3. unknown (Investigate)
Slack: 0.068 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][row][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[0][wdata][9]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__o21ai_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 4. unknown (Investigate)
Slack: 0.079 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][row][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][is_write]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__o21ai_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 5. unknown (Investigate)
Slack: 0.081 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][row][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][col][0]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__o21ai_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 6. unknown (Investigate)
Slack: 0.083 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][row][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][3]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__o21ai_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 7. unknown (Investigate)
Slack: 0.086 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][row][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][11]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__o21ai_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 8. unknown (Investigate)
Slack: 0.087 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][row][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][10]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__o21ai_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 9. unknown (Investigate)
Slack: 0.087 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][row][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][17]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__o21ai_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

### 10. unknown (Investigate)
Slack: 0.088 ns
Path group: clk
Startpoint: `u_request_queue_entries_q_reg[1][row][1]/Q`
Endpoint: `u_request_queue_entries_q_reg[2][wdata][14]/D`
Dominant cells: sky130_fd_sc_hd__dfxtp_1, sky130_fd_sc_hd__inv_2, sky130_fd_sc_hd__o221ai_1, sky130_fd_sc_hd__nor2_1, sky130_fd_sc_hd__o21ai_2, sky130_fd_sc_hd__nor2_2, sky130_fd_sc_hd__nand2b_1, sky130_fd_sc_hd__o21ai_1
- Collect full path, QoR, fanout, transition, capacitance, and congestion reports before applying changes.

RTL behavior is never changed by this analyzer. RTL-facing output is advisory only.

Limits: die footprint <= 8 mm²; reported total power <= 2 W.

Physical agent selected attempt 2: All three eligible presets have 0 DRC/antenna violations, but none pass hold at the requested 4.7619 ns period (hold WNS is negative in all cases), so final timing cannot be considered passed. Pick the most promising checkpoint for hold recovery while preserving setup margin: attempt 2 has the best setup slack (setup WNS = +0.057 ns) but slightly worse hold slack than attempt 3 (hold WNS = -0.032 ns vs -0.027 ns). Attempt 1 is clearly worse on setup (setup WNS = -0.061 ns) and also has more negative hold (-0.035 ns), so it’s the least recoverable. Between attempts 2 and 3, attempt 3 has less negative hold WNS (smaller recovery needed) while both have no setup violations; however attempt 2 provides more setup headroom (+0.057 vs +0.048), which helps because hold fixes often add small setup cost. Therefore choose attempt 2 as the best balance of recoverability and headroom.

Attempt 1 (preset): hold_violated; WNS -0.061; measurements {'die_area_mm2': 0.0887801472, 'total_power_w': 0.0202937, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 2 (preset): hold_violated; WNS 0.057; measurements {'die_area_mm2': 0.0962835936, 'total_power_w': 0.02042229, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 3 (preset): hold_violated; WNS 0.048; measurements {'die_area_mm2': 0.105269712, 'total_power_w': 0.02052757, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}

Attempt 4 (ai_resize): passed; WNS 0.051; measurements {'die_area_mm2': 0.0962835936, 'total_power_w': 0.02047892, 'max_die_area_mm2': 8.0, 'max_power_w': 2.0, 'within_limits': True, 'power_basis': 'Innovus report_power; activity and analysis conditions inherited from the design'}
AI rationale: Selected source attempt/build: attempt 2 (build_GDSII_sa738476_210MHz_02).

Why this source: geometry shows no DRC violations, die area is tiny (die_area_mm2=0.0963, well under 4mm^2), and power is far below the limit (total_power_w=0.0204W, well under 2W). Most importantly, setup already passes at the target period (setup WNS=+0.057ns on timing_postroute), so we will preserve that while repairing the negative hold. The hold report for the same build shows multiple violated hold endpoints with the most negative slack around -0.032ns (hold WNS=-0.032ns).

Measured timing evidence motivating the repair:

1) Setup is passing with comfortable margin.
- Path 1 to rsp_rdata_q_reg[14]/D has setup slack +0.057ns (Required 4.850ns, Arrival 4.793ns).
- Path 2 to u_request_queue_entries_q_reg[2][is_write]/D has setup slack +0.074ns.
Thus, we should avoid aggressive changes that significantly increase data-path delay.

2) Hold is failing on very short/near-beginpoint paths (classic “need more delay at the sink” situation).
- Hold Path 1: u_request_queue_entries_q_reg[2][wdata][27]/D has Slack = -0.032ns.
- Other failing hold paths similarly show about -0.029 to -0.031ns (e.g., wdata[2], wdata[9], wdata[20], wdata[6], etc.).
In each shown violated hold path, the data arrives through exactly one gate stage (e.g., g109606__2802, g109581__8246, g109512__6260), then immediately into the capturing flop D. That indicates we can fix hold by adding a small amount of non-inverting delay at the sequential data sink rather than re-timing the whole combinational network.

3) Geometry evidence:
- ddr4_controller_top.geom.rpt reports: “No DRC violations were found.”
This supports that any hold repair can focus purely on timing (no obvious physical breakage).

Proposed repair strategy (small, evidence-based): insert a small delay element at the failing hold sinks using the provided buffer insertion options.
- The hold violations repeatedly end at u_request_queue_entries_q_reg[*][wdata][*]/D pins, and the provided buffer_choices enumerate legal buffer cells for several of these D pins.
- Adding an insertion-buffer at the D pin increases effective data arrival time at the capturing flop for early (hold) checks, improving hold slack, while typically having limited impact on setup if the inserted delay is kept minimal.

Targeted pins for insertion-buffer:
- u_request_queue_entries_q_reg[2][wdata][27]/D is one of the worst offenders (hold slack -0.032ns). However, it is not present in buffer_choices; therefore we choose a closest legal set from buffer_choices that correspond to the other shown failing endpoints (for which insertion is explicitly legal):
  • u_request_queue_entries_q_reg[0][wdata][9]/D (hold slack -0.030ns)
  • u_request_queue_entries_q_reg[0][wdata][20]/D (hold slack -0.030ns)
  • u_request_queue_entries_q_reg[1][wdata][6]/D (hold slack -0.029ns)
  • u_request_queue_entries_q_reg[0][wdata][30]/D (hold slack -0.029ns)
  • u_request_queue_entries_q_reg[1][wdata][9]/D (hold slack -0.029ns)
  • u_request_queue_entries_q_reg[0][wdata][8]/D also appears violated, and is present in buffer_choices (we can cover it if needed).

Given we can only make a small legal experiment, we will start with one of the most critical legal endpoints: u_request_queue_entries_q_reg[0][wdata][9]/D.
- This is a direct one-gate hold path in the report: txn_wdata[9] -> g109512__6260 (sky130_fd_sc_hd__a22o_1) -> u_request_queue_entries_q_reg[0][wdata][9]/D.
- Adding a buffer at /D should add hold margin without altering the boolean function.

Expected tradeoff: setup may slightly degrade on paths feeding these flops, but the design shows setup slack is positive (+0.057ns at worst among shown paths), and the inserted delay should be kept as small as possible by choosing the smallest allowed buffer variant from buffer_choices.

Constraints/power/area compliance:
- die_area is 0.0963mm^2 and total_power is 0.0204W in the selected source build, so we have large headroom. Still, after execution, we must re-check both die area and total power against HARD LIMITS.

