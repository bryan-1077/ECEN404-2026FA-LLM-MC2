`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler (
    input  logic         clk,
    input  logic         rst_n,
    input  logic [3:0]   bank_active,
    input  logic [39:0]  bank_open_row,
    input  logic         cmd_ready,
    input  logic         ref_req,
    input  logic [203:0] req_array,
    input  logic [3:0]   req_valid,
    input  logic         timing_ok,
    output logic [1:0]   sel_idx,
    output logic         issue_valid,
    output logic         issue_ref,
    output logic         issue_txn
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int DEPTH         = 4;
    localparam int NUM_BANKS     = 4;
    localparam int ROW_WIDTH     = 10;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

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
    // Internal signal declarations
    // ------------------------------------------------------------------
    request_t             req_q    [DEPTH];
    logic [ROW_WIDTH-1:0] open_row [NUM_BANKS];
    logic [DEPTH-1:0]     row_hit;

    logic                 cand_valid;
    logic [SEL_WIDTH-1:0] cand_idx;

    logic                 candidate_valid;
    logic                 candidate_success;
    logic                 candidate_blocked;

    logic                 locked_q;
    logic [SEL_WIDTH-1:0] locked_idx_q;

    logic                 successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int u = 0; u < DEPTH; u++) begin
            req_q[u] = request_t'(req_array[u*REQUEST_WIDTH +: REQUEST_WIDTH]);
        end
    end

    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            row_hit[j] = req_valid[j]
                      && bank_active[req_q[j].bank]
                      && (open_row[req_q[j].bank] == req_q[j].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: ascending scan, lowest-index row hit,
    // else lowest-index valid request
    // ------------------------------------------------------------------
    always_comb begin
        logic                 hit_found;
        logic                 valid_found;
        logic [SEL_WIDTH-1:0] hit_idx;
        logic [SEL_WIDTH-1:0] valid_idx;

        hit_found   = 1'b0;
        valid_found = 1'b0;
        hit_idx     = {SEL_WIDTH{1'b0}};
        valid_idx   = {SEL_WIDTH{1'b0}};

        // Fallback: lowest-index valid request (ascending scan, first match wins)
        for (int vi = 0; vi < DEPTH; vi++) begin
            if (req_valid[vi] && !valid_found) begin
                valid_found = 1'b1;
                valid_idx   = SEL_WIDTH'(vi);
            end
        end

        // Preferred: lowest-index row-hit request (ascending scan, first match wins)
        for (int hi = 0; hi < DEPTH; hi++) begin
            if (row_hit[hi] && !hit_found) begin
                hit_found = 1'b1;
                hit_idx   = SEL_WIDTH'(hi);
            end
        end

        cand_valid = hit_found || valid_found;
        cand_idx   = hit_found ? hit_idx : valid_idx;
    end

    // ------------------------------------------------------------------
    // Outputs
    // ------------------------------------------------------------------
    always_comb begin
        sel_idx     = locked_q ? locked_idx_q : cand_idx;
        issue_valid = locked_q ? req_valid[locked_idx_q] : cand_valid;

        issue_ref   = ref_req && cmd_ready && timing_ok;
        issue_txn   = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    always_comb begin
        successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    // ------------------------------------------------------------------
    // Lock acquisition conditions (unlocked candidate only)
    // ------------------------------------------------------------------
    always_comb begin
        candidate_valid   = cand_valid && !locked_q;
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
        end else begin
            if (locked_q) begin
                if (successful_issue) begin
                    locked_q     <= 1'b0;
                    locked_idx_q <= {SEL_WIDTH{1'b0}};
                end
            end else if (candidate_blocked) begin
                locked_q     <= 1'b1;
                locked_idx_q <= cand_idx;
            end
        end
    end

endmodule