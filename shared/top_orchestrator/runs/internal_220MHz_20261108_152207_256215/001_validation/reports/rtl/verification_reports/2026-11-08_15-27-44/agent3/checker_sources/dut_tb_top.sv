`timescale 1ns/1ps
module dut_tb_top;
    import uvm_pkg::*;
    import dut_pkg::*;
    logic clk = 0;
    always #5ns clk = ~clk;
    dut_if bus(clk);
    virtual dut_if vif;
    ddr4_controller_top dut (
        .clk(clk),
        .rst_n(bus.rst_n),
        .txn_valid(bus.txn_valid),
        .txn_is_write(bus.txn_is_write),
        .txn_addr(bus.txn_addr),
        .txn_wdata(bus.txn_wdata),
        .txn_bank(bus.txn_bank),
        .txn_ready(bus.txn_ready),
        .cmd_ready(bus.dut_port_cmd_ready),
        .rsp_valid(bus.rsp_valid),
        .rsp_rdata(bus.rsp_rdata)
    );
    // Central simulation-only observability adapter. No DUT counters or memory
    // values enter the reference model. No production RTL ports are changed.
    assign bus.dispatch = dut.dispatch_fire;
    assign bus.completion = dut.completion_fire;
    assign bus.slot = dut.selected_index;
    assign bus.selected_bank = dut.selected_bank;
    assign bus.selected_addr = dut.selected_addr;
    assign bus.selected_write = dut.selected_req.is_write;
    assign bus.selected_data = dut.selected_req.wdata;
    assign bus.service_pending = dut.service_pending_q;
    assign bus.service_bank = dut.service_bank_q;
    assign bus.service_addr = dut.service_addr_q;
    assign bus.service_write = dut.service_is_write_q;
    assign bus.service_data = dut.service_wdata_q;
    assign bus.row_closed = dut.is_row_closed;
    assign bus.row_hit = dut.is_row_hit;
    assign bus.row_miss = dut.is_row_miss;
    assign bus.row_open = dut.row_open_valid;
    assign bus.open_rows[0*2 +: 2] = dut.open_row[0];
    assign bus.open_rows[1*2 +: 2] = dut.open_row[1];
    assign bus.open_rows[2*2 +: 2] = dut.open_row[2];
    assign bus.open_rows[3*2 +: 2] = dut.open_row[3];
    assign bus.queue_empty = dut.queue_empty;
    assign bus.queue_full = dut.queue_full;
    assign bus.bank_commands = dut.bank_cmd_valid;
    assign bus.act = dut.act_pulse;
    assign bus.refresh = dut.ref_req;
    initial begin
        $dumpfile("build_auto/controller.vcd");
        // Dump explicit nets/variables: VCS rejects an interface instance here.
        $dumpvars(0,
            clk,
            bus.rst_n,
            bus.txn_valid,
            bus.txn_is_write,
            bus.txn_addr,
            bus.txn_wdata,
            bus.txn_bank,
            bus.txn_ready,
            bus.dut_port_cmd_ready,
            bus.rsp_valid,
            bus.rsp_rdata,
            bus.dispatch,
            bus.completion,
            bus.slot,
            bus.selected_bank,
            bus.selected_addr,
            bus.selected_write,
            bus.selected_data,
            bus.service_pending,
            bus.service_bank,
            bus.service_addr,
            bus.service_write,
            bus.service_data,
            bus.row_closed,
            bus.row_hit,
            bus.row_miss,
            bus.row_open,
            bus.open_rows,
            bus.queue_empty,
            bus.queue_full,
            bus.bank_commands,
            bus.act,
            bus.refresh
        );
        vif = bus;
        uvm_config_db#(virtual dut_if)::set(null, "*", "vif", vif);
        run_test("dut_test");
    end
    initial begin
        repeat (378240) @(posedge clk);
        $display("AGENT2_SYSTEM_TIMEOUT|cycle=%0d|scenario=%s", bus.cycle, bus.active_scenario);
        $fatal(1, "System verification watchdog: drain/progress was not proven");
    end
endmodule
