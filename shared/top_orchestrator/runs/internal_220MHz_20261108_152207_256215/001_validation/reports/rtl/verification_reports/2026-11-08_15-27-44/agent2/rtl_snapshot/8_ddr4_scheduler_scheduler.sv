`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic                                                clk,
    input  logic                                                rst_n,
    input  logic [3:0]                                          bank_active,
    input  logic [39:0]                                         bank_open_row,
    input  logic                                                cmd_ready,
    input  logic                                                ref_req,
    input  logic [203:0]                                        req_array,
    input  logic [3:0]                                          req_valid,
    input  logic                                                timing_ok,
    output logic                                                issue_ref,
    output logic                                                issue_txn,
    output logic                                                issue_valid,
    output logic [(((DEPTH <= 1) ? 1 : $clog2(DEPTH)) - 1):0]   sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ROW_WIDTH     = 10;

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
    // Internal signals
    // ------------------------------------------------------------------
    request_t              req_unpacked [DEPTH];
    logic [DEPTH-1:0]      row_hit;

    logic                  row_hit_found;
    logic [SEL_WIDTH-1:0]  row_hit_idx;
    logic                  valid_found;
    logic [SEL_WIDTH-1:0]  valid_idx;

    logic                  cand_found;
    logic [SEL_WIDTH-1:0]  cand_idx;

    logic                  locked_q;
    logic [SEL_WIDTH-1:0]  locked_idx_q;

    logic                  candidate_valid;
    logic                  candidate_success;
    logic                  candidate_blocked;
    logic                  successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_unpacked[i] = req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // row_hit[i] = req_valid[i] && bank_active[bank] && (open_row[bank] == row)
    // ------------------------------------------------------------------
    always_comb begin
        for (int b = 0; b < DEPTH; b++) begin
            row_hit[b] = req_valid[b]
                         && bank_active[req_unpacked[b].bank]
                         && (bank_open_row[int'(req_unpacked[b].bank)*ROW_WIDTH +: ROW_WIDTH]
                             == req_unpacked[b].row);
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index row-hit scan (ascending order)
    // ------------------------------------------------------------------
    always_comb begin
        row_hit_found = 1'b0;
        row_hit_idx   = {SEL_WIDTH{1'b0}};
        for (int j = 0; j < DEPTH; j++) begin
            if (row_hit[j] && !row_hit_found) begin
                row_hit_found = 1'b1;
                row_hit_idx   = SEL_WIDTH'(j);
            end
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index valid scan (ascending order)
    // ------------------------------------------------------------------
    always_comb begin
        valid_found = 1'b0;
        valid_idx   = {SEL_WIDTH{1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            if (req_valid[k] && !valid_found) begin
                valid_found = 1'b1;
                valid_idx   = SEL_WIDTH'(k);
            end
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: row-hit first, else first valid
    // ------------------------------------------------------------------
    always_comb begin
        if (row_hit_found) begin
            cand_found = 1'b1;
            cand_idx   = row_hit_idx;
        end else begin
            cand_found = valid_found;
            cand_idx   = valid_idx;
        end
    end

    // ------------------------------------------------------------------
    // Selected index and validity (locked selection holds stable)
    // ------------------------------------------------------------------
    always_comb begin
        if (locked_q) begin
            sel_idx     = locked_idx_q;
            issue_valid = req_valid[locked_idx_q];
        end else begin
            sel_idx     = cand_idx;
            issue_valid = cand_found;
        end
    end

    // ------------------------------------------------------------------
    // Issue decode: refresh has priority, mutually exclusive with txn
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref = ref_req && cmd_ready && timing_ok;
        issue_txn = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    always_comb begin
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        candidate_valid   = issue_valid;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // ------------------------------------------------------------------
    // Lock state: acquire only on a blocked candidate with !ref_req,
    // clear only after a successful transaction issue.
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
                    locked_q     <= 1'b1;
                    locked_idx_q <= locked_idx_q;
                end
            end else if (candidate_blocked) begin
                locked_q     <= 1'b1;
                locked_idx_q <= cand_idx;
            end else begin
                locked_q     <= 1'b0;
                locked_idx_q <= {SEL_WIDTH{1'b0}};
            end
        end
    end

endmodule