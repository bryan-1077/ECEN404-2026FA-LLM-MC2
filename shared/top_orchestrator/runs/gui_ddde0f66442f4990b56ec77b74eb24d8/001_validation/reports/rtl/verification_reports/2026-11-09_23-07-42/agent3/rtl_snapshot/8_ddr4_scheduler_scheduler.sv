`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4,
    parameter int ROW_WIDTH = 10
) (
    input  logic                             clk,
    input  logic                             rst_n,
    input  logic [DEPTH*51-1:0]              req_array,
    input  logic [DEPTH-1:0]                 req_valid,
    input  logic [NUM_BANKS-1:0]             bank_active,
    input  logic [NUM_BANKS*ROW_WIDTH-1:0]   bank_open_row,
    input  logic                             cmd_ready,
    input  logic                             timing_ok,
    input  logic                             ref_req,
    output logic                             issue_valid,
    output logic                             issue_txn,
    output logic                             issue_ref,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    // ------------------------------------------------------------------
    // Request payload type (no valid field; req_valid is sole validity)
    // ------------------------------------------------------------------
    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    request_t [DEPTH-1:0] req_q;

    logic [DEPTH-1:0]     row_hit;

    logic [SEL_WIDTH-1:0] cand_idx;
    logic                 cand_valid;

    logic                 locked_q;
    logic [SEL_WIDTH-1:0] locked_idx_q;

    logic                 candidate_valid;
    logic                 candidate_success;
    logic                 candidate_blocked;
    logic                 successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed vector port into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int u = 0; u < DEPTH; u++) begin
            req_q[u] = req_array[u*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        logic [ROW_WIDTH-1:0] open_row;
        for (int h = 0; h < DEPTH; h++) begin
            open_row   = bank_open_row[(ROW_WIDTH * int'(req_q[h].bank)) +: ROW_WIDTH];
            row_hit[h] = req_valid[h] && bank_active[req_q[h].bank] &&
                         (open_row == req_q[h].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row-hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        logic found;
        cand_idx   = {SEL_WIDTH{1'b0}};
        cand_valid = 1'b0;
        found      = 1'b0;

        for (int s = 0; s < DEPTH; s++) begin
            if (!found && row_hit[s]) begin
                cand_idx   = SEL_WIDTH'(s);
                cand_valid = 1'b1;
                found      = 1'b1;
            end
        end

        if (!found) begin
            for (int f = 0; f < DEPTH; f++) begin
                if (!found && req_valid[f]) begin
                    cand_idx   = SEL_WIDTH'(f);
                    cand_valid = 1'b1;
                    found      = 1'b1;
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // Selected index / validity (locked selection holds stable)
    // ------------------------------------------------------------------
    always_comb begin
        if (locked_q) begin
            sel_idx     = locked_idx_q;
            issue_valid = req_valid[locked_idx_q];
        end else begin
            sel_idx     = cand_idx;
            issue_valid = cand_valid;
        end
    end

    // ------------------------------------------------------------------
    // Issue decisions (refresh has priority)
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref         = ref_req && cmd_ready && timing_ok;
        issue_txn         = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        candidate_valid   = issue_valid;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // ------------------------------------------------------------------
    // Lock state
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            locked_q     <= 1'b0;
            locked_idx_q <= {SEL_WIDTH{1'b0}};
        end else if (successful_issue) begin
            locked_q     <= 1'b0;
            locked_idx_q <= {SEL_WIDTH{1'b0}};
        end else if (!locked_q && candidate_blocked) begin
            locked_q     <= 1'b1;
            locked_idx_q <= cand_idx;
        end else begin
            locked_q     <= locked_q;
            locked_idx_q <= locked_idx_q;
        end
    end

endmodule