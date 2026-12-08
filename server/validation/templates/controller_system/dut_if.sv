`timescale 1ns/1ps
// Reviewed system adapter. All hierarchy references live in dut_tb_top only.
interface dut_if(input logic clk);
    localparam int BANK_W = @BANK_W@;
    localparam int ADDR_W = @ADDR_W@;
    localparam int DATA_W = @DATA_W@;
    localparam int BANKS = @BANKS@;
    localparam int ROW_W = @ROW_W@;
    logic rst_n = 0;
    logic txn_valid = 0, txn_is_write = 0;
    logic [BANK_W-1:0] txn_bank = '0;
    logic [ADDR_W-1:0] txn_addr = '0;
    logic [DATA_W-1:0] txn_wdata = '0;
    wire txn_ready, rsp_valid;
    wire [DATA_W-1:0] rsp_rdata;
    // Additional real DUT outputs, discovered from Agent 1 port metadata.
@ADDITIONAL_PORT_SIGNALS@
    wire dispatch, completion, selected_write, service_pending, service_write;
    wire [BANK_W-1:0] selected_bank, service_bank;
    wire [ADDR_W-1:0] selected_addr, service_addr;
    wire [DATA_W-1:0] selected_data, service_data;
    wire [@SLOT_W@-1:0] slot;
    wire row_closed, row_hit, row_miss, queue_empty, queue_full, act, refresh;
    wire [BANKS-1:0] row_open;
    wire [BANKS-1:0] bank_commands;
    wire [BANKS*ROW_W-1:0] open_rows;
    int cycle = 0, epoch_cycle = 0, outstanding = 0, pending_responses = 0;
    string active_scenario = "startup_reset";
    clocking mon @(posedge clk);
        default input #1step;
        input rst_n, txn_valid, txn_is_write, txn_bank, txn_addr, txn_wdata;
        input txn_ready, rsp_valid, rsp_rdata;
@ADDITIONAL_PORT_MONITOR_INPUTS@
        input dispatch, completion, slot, selected_bank, selected_addr, selected_write, selected_data;
        input service_pending, service_bank, service_addr, service_write, service_data;
        input row_closed, row_hit, row_miss, row_open, open_rows, queue_empty, queue_full, bank_commands, act, refresh;
    endclocking
endinterface
