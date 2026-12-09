`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4,
    parameter int ROW_WIDTH = 10,
    localparam int SEL_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
) (
    input  logic                            clk,
    input  logic                            rst_n,
    input  logic [DEPTH*51-1:0]             req_array,
    input  logic [DEPTH-1:0]                req_valid,
    input  logic [NUM_BANKS-1:0]            bank_active,
    input  logic [NUM_BANKS*ROW_WIDTH-1:0]  bank_open_row,
    input  logic                            ref_req,
    input  logic                            cmd_ready,
    input  logic                            timing_ok,
    output logic [SEL_WIDTH-1:0]            sel_idx,
    output logic                            issue_valid,
    output logic                            issue_txn,
    output logic                            issue_ref
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;

    // ------------------------------------------------------------------
    // Request payload type (bank[2], row[10], col[6], is_write[1], wdata[32])
    // ------------------------------------------------------------------
    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // ------------------------------------------------------------------
    // Internal signal declarations
    // ------------------------------------------------------------------
    request_t                  unpacked_req [DEPTH];
    logic [ROW_WIDTH-1:0]      open_row     [NUM_BANKS];
    logic [DEPTH-1:0]          row_hit;

    logic                      row_hit_found;
    logic [SEL_WIDTH-1:0]      row_hit_idx;
    logic                      valid_found;
    logic [SEL_WIDTH-1:0]      valid_idx;

    logic                      candidate_valid;
    logic [SEL_WIDTH-1:0]      candidate_idx;
    logic                      candidate_success;
    logic                      candidate_blocked;

    logic                      locked_q;
    logic [SEL_WIDTH-1:0]      locked_idx_q;

    logic                      successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            unpacked_req[i] = req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Unpack open-row vector per bank
    // ------------------------------------------------------------------
    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int k = 0; k < DEPTH; k++) begin
            row_hit[k] = req_valid[k]
                       && bank_active[unpacked_req[k].bank]
                       && (open_row[unpacked_req[k].bank] == unpacked_req[k].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        row_hit_found = 1'b0;
        row_hit_idx   = {SEL_WIDTH{1'b0}};
        valid_found   = 1'b0;
        valid_idx     = {SEL_WIDTH{1'b0}};

        for (int m = 0; m < DEPTH; m++) begin
            if (!row_hit_found && row_hit[m]) begin
                row_hit_found = 1'b1;
                row_hit_idx   = SEL_WIDTH'(m);
            end
        end

        for (int n = 0; n < DEPTH; n++) begin
            if (!valid_found && req_valid[n]) begin
                valid_found = 1'b1;
                valid_idx   = SEL_WIDTH'(n);
            end
        end

        candidate_valid = row_hit_found || valid_found;
        candidate_idx   = row_hit_found ? row_hit_idx : valid_idx;
    end

    // ------------------------------------------------------------------
    // Selected index / validity (locked selection has precedence)
    // ------------------------------------------------------------------
    always_comb begin
        if (locked_q) begin
            sel_idx     = locked_idx_q;
            issue_valid = req_valid[locked_idx_q];
        end else begin
            sel_idx     = candidate_idx;
            issue_valid = candidate_valid;
        end
    end

    // ------------------------------------------------------------------
    // Issue decisions (refresh has priority; mutually exclusive)
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref        = ref_req && cmd_ready && timing_ok;
        issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // ------------------------------------------------------------------
    // Lock state: acquire only on a blocked candidate, clear only on
    // successful transaction issue
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            locked_q     <= 1'b0;
            locked_idx_q <= {SEL_WIDTH{1'b0}};
        end else begin
            if (locked_q) begin
                if (successful_issue) begin
                    locked_q <= 1'b0;
                end
            end else if (candidate_blocked) begin
                locked_q     <= 1'b1;
                locked_idx_q <= candidate_idx;
            end
        end
    end

endmodule