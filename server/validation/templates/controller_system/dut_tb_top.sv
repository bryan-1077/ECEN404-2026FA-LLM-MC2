`timescale 1ns/1ps
module dut_tb_top;
    import uvm_pkg::*;
    import dut_pkg::*;
    logic clk = 0;
    always #5ns clk = ~clk;
    dut_if bus(clk);
    virtual dut_if vif;
    @DUT_TOP@ dut (
@DUT_PORT_CONNECTIONS@
    );
    // Central simulation-only observability adapter. No DUT counters or memory
    // values enter the reference model. No production RTL ports are changed.
@OBSERVATION_BINDINGS@
    initial begin
        $dumpfile("build_auto/controller.vcd");
        // Dump explicit nets/variables: VCS rejects an interface instance here.
        $dumpvars(0,
@WAVEFORM_SIGNALS@
        );
        vif = bus;
        uvm_config_db#(virtual dut_if)::set(null, "*", "vif", vif);
        run_test("dut_test");
    end
    initial begin
        repeat (@MAX_CYCLES@) @(posedge clk);
        $display("AGENT2_SYSTEM_TIMEOUT|cycle=%0d|scenario=%s", bus.cycle, bus.active_scenario);
        $fatal(1, "System verification watchdog: drain/progress was not proven");
    end
endmodule
