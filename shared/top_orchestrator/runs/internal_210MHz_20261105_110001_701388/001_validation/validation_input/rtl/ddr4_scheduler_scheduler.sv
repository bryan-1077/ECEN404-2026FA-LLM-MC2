`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic [3:0]   bank_active,
    input  logic [39:0]  bank_open_row,
    input  logic         cmd_ready,
    input  logic         ref_req,
    input  logic [203:0] req_array,
    input  logic [3:0]   req_valid,
    input  logic         timing_ok,
    output logic         issue_ref,
    output logic         issue_txn,
    output logic         issue_valid,
    output logic [(((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1):0] sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ROW_WIDTH     = 10;
    localparam int BANK_WIDTH    = 2;

    // ------------------------------------------------------------------
    // Request payload type (51 bits)
    // ------------------------------------------------------------------
    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // ------------------------------------------------------------------
    // Internal signals (declared before use)
    // ------------------------------------------------------------------
    request_t                 req_unpacked [DEPTH];
    logic [DEPTH-1:0]         row_hit;

    logic                     found_hit;
    logic                     candidate_valid;
    logic [SEL_WIDTH-1:0]     candidate_idx;

    logic                     locked_q;
    logic [SEL_WIDTH-1:0]     locked_idx_q;

    logic                     candidate_success;
    logic                     candidate_blocked;
    logic                     successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_unpacked[i] = request_t'(req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH]);
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // row_hit[i] = req_valid[i] && bank_active[bank] && (open_row[bank] == row)
    // ------------------------------------------------------------------
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            row_hit[j] = req_valid[j]
                      && bank_active[req_unpacked[j].bank[BANK_WIDTH-1:0]]
                      && (bank_open_row[(req_unpacked[j].bank * ROW_WIDTH) +: ROW_WIDTH]
                          == req_unpacked[j].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        found_hit       = 1'b0;
        candidate_valid = 1'b0;
        candidate_idx   = {SEL_WIDTH{1'b0}};

        for (int k = 0; k < DEPTH; k++) begin
            if (!found_hit && row_hit[k]) begin
                found_hit       = 1'b1;
                candidate_valid = 1'b1;
                candidate_idx   = SEL_WIDTH'(k);
            end
        end

        if (!found_hit) begin
            for (int m = 0; m < DEPTH; m++) begin
                if (!candidate_valid && req_valid[m]) begin
                    candidate_valid = 1'b1;
                    candidate_idx   = SEL_WIDTH'(m);
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // Selected index / issue_valid (locked selection has precedence)
    // sel_idx width is derived from DEPTH (SEL_WIDTH), never hardcoded.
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
    // Issue decisions (refresh has priority)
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
    // successful transaction issue. Synchronous active-low reset.
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            locked_q     <= 1'b0;
            locked_idx_q <= {SEL_WIDTH{1'b0}};
        end else begin
            if (locked_q) begin
                if (successful_issue) begin
                    locked_q     <= 1'b0;
                    locked_idx_q <= {SEL_WIDTH{1'b0}};
                end else begin
                    locked_q     <= locked_q;
                    locked_idx_q <= locked_idx_q;
                end
            end else begin
                if (candidate_blocked) begin
                    locked_q     <= 1'b1;
                    locked_idx_q <= candidate_idx;
                end else begin
                    locked_q     <= 1'b0;
                    locked_idx_q <= {SEL_WIDTH{1'b0}};
                end
            end
        end
    end

endmodule