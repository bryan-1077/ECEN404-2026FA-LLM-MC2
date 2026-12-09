`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic [3:0]                                      bank_active,
    input  logic [39:0]                                     bank_open_row,
    input  logic                                            cmd_ready,
    input  logic                                            ref_req,
    input  logic [203:0]                                    req_array,
    input  logic [3:0]                                      req_valid,
    input  logic                                            timing_ok,
    output logic                                            issue_ref,
    output logic                                            issue_txn,
    output logic                                            issue_valid,
    output logic [(((DEPTH <= 1) ? 1 : $clog2(DEPTH)) - 1):0] sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ROW_WIDTH     = 10;
    localparam int BANK_WIDTH    = 2;

    // ------------------------------------------------------------------
    // Request payload type (packed, 51 bits)
    // ------------------------------------------------------------------
    typedef struct packed {
        logic [BANK_WIDTH-1:0] bank;
        logic [ROW_WIDTH-1:0]  row;
        logic [5:0]            col;
        logic                  is_write;
        logic [31:0]           wdata;
    } request_t;

    // ------------------------------------------------------------------
    // Internal signals
    // ------------------------------------------------------------------
    request_t                 req_q      [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row   [NUM_BANKS];
    logic [DEPTH-1:0]         row_hit;

    logic                     hit_found;
    logic                     val_found;
    logic [SEL_WIDTH-1:0]     hit_idx;
    logic [SEL_WIDTH-1:0]     val_idx;

    logic [SEL_WIDTH-1:0]     new_sel_idx;
    logic                     new_sel_valid;

    logic [SEL_WIDTH-1:0]     cand_idx;
    logic                     cand_valid;

    logic                     candidate_success;
    logic                     candidate_blocked;
    logic                     successful_issue;

    logic                     locked;
    logic [SEL_WIDTH-1:0]     locked_idx;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_q[i] = req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Unpack per-bank open row
    // ------------------------------------------------------------------
    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[(b*ROW_WIDTH) +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            row_hit[j] = req_valid[j]
                         && bank_active[req_q[j].bank]
                         && (open_row[req_q[j].bank] == req_q[j].row);
        end
    end

    // ------------------------------------------------------------------
    // Selection: lowest-index row hit, else lowest-index valid
    // (ascending index scan)
    // ------------------------------------------------------------------
    always_comb begin
        hit_found = 1'b0;
        val_found = 1'b0;
        hit_idx   = {SEL_WIDTH{1'b0}};
        val_idx   = {SEL_WIDTH{1'b0}};

        for (int k = 0; k < DEPTH; k++) begin
            if (row_hit[k] && !hit_found) begin
                hit_found = 1'b1;
                hit_idx   = SEL_WIDTH'(k);
            end
        end

        for (int m = 0; m < DEPTH; m++) begin
            if (req_valid[m] && !val_found) begin
                val_found = 1'b1;
                val_idx   = SEL_WIDTH'(m);
            end
        end

        if (hit_found) begin
            new_sel_idx   = hit_idx;
            new_sel_valid = 1'b1;
        end else if (val_found) begin
            new_sel_idx   = val_idx;
            new_sel_valid = 1'b1;
        end else begin
            new_sel_idx   = {SEL_WIDTH{1'b0}};
            new_sel_valid = 1'b0;
        end
    end

    // ------------------------------------------------------------------
    // Candidate: locked index holds while blocked
    // ------------------------------------------------------------------
    always_comb begin
        if (locked) begin
            cand_idx   = locked_idx;
            cand_valid = req_valid[locked_idx];
        end else begin
            cand_idx   = new_sel_idx;
            cand_valid = new_sel_valid;
        end
    end

    // ------------------------------------------------------------------
    // Outputs
    // ------------------------------------------------------------------
    always_comb begin
        sel_idx     = cand_idx;
        issue_valid = cand_valid;
        issue_ref   = ref_req && cmd_ready && timing_ok;
        issue_txn   = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    always_comb begin
        candidate_success = cand_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = cand_valid && !ref_req && !candidate_success;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    // ------------------------------------------------------------------
    // Lock state (synchronous active-low reset)
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            locked     <= 1'b0;
            locked_idx <= {SEL_WIDTH{1'b0}};
        end else begin
            if (locked) begin
                if (successful_issue) begin
                    locked     <= 1'b0;
                    locked_idx <= {SEL_WIDTH{1'b0}};
                end
            end else if (candidate_blocked) begin
                locked     <= 1'b1;
                locked_idx <= new_sel_idx;
            end
        end
    end

endmodule