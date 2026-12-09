`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH         = 4,
    parameter int SEL_IDX_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
) (
    input  logic                     clk,
    input  logic                     rst_n,
    input  logic [3:0]               bank_active,
    input  logic [39:0]              bank_open_row,
    input  logic                     cmd_ready,
    input  logic                     ref_req,
    input  logic [203:0]             req_array,
    input  logic [3:0]               req_valid,
    input  logic                     timing_ok,
    output logic [SEL_IDX_WIDTH-1:0] sel_idx,
    output logic                     issue_valid,
    output logic                     issue_ref,
    output logic                     issue_txn
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ROW_WIDTH     = 10;
    localparam int NUM_BANKS     = 4;

    // ------------------------------------------------------------------
    // Request payload type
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
    request_t              reqs [DEPTH];
    logic [ROW_WIDTH-1:0]  bank_row [NUM_BANKS];
    logic [DEPTH-1:0]      row_hit;

    logic                  hit_found;
    logic [SEL_WIDTH-1:0]  hit_idx;
    logic                  valid_found;
    logic [SEL_WIDTH-1:0]  valid_idx;

    logic                  candidate_valid;
    logic [SEL_WIDTH-1:0]  candidate_idx;
    logic                  candidate_success;
    logic                  candidate_blocked;

    logic                  locked;
    logic [SEL_WIDTH-1:0]  locked_idx;

    logic [SEL_WIDTH-1:0]  sel_idx_int;
    logic                  successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            reqs[i] = req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Unpack open-row vector per bank
    // ------------------------------------------------------------------
    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            bank_row[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            row_hit[j] = req_valid[j]
                         && bank_active[reqs[j].bank]
                         && (bank_row[reqs[j].bank] == reqs[j].row);
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index row-hit selection (ascending scan)
    // ------------------------------------------------------------------
    always_comb begin
        hit_found = 1'b0;
        hit_idx   = {SEL_WIDTH{1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            if (row_hit[k] && !hit_found) begin
                hit_found = 1'b1;
                hit_idx   = SEL_WIDTH'(k);
            end
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index valid selection (ascending scan, fallback)
    // ------------------------------------------------------------------
    always_comb begin
        valid_found = 1'b0;
        valid_idx   = {SEL_WIDTH{1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            if (req_valid[m] && !valid_found) begin
                valid_found = 1'b1;
                valid_idx   = SEL_WIDTH'(m);
            end
        end
    end

    // ------------------------------------------------------------------
    // Candidate (unlocked) selection
    // ------------------------------------------------------------------
    always_comb begin
        candidate_valid = hit_found || valid_found;
        candidate_idx   = hit_found ? hit_idx : valid_idx;
    end

    // ------------------------------------------------------------------
    // Selected index / validity (locked selection takes precedence)
    // ------------------------------------------------------------------
    always_comb begin
        if (locked) begin
            sel_idx_int = locked_idx;
            issue_valid = req_valid[locked_idx];
        end else begin
            sel_idx_int = candidate_idx;
            issue_valid = candidate_valid;
        end
    end

    assign sel_idx = sel_idx_int;

    // ------------------------------------------------------------------
    // Issue decisions (refresh has priority; mutually exclusive)
    // ------------------------------------------------------------------
    assign issue_ref        = ref_req && cmd_ready && timing_ok;
    assign issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    assign successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

    // ------------------------------------------------------------------
    // Candidate success / blocked (lock acquisition conditions)
    // ------------------------------------------------------------------
    assign candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
    assign candidate_blocked = candidate_valid && !ref_req && !candidate_success;

    // ------------------------------------------------------------------
    // Lock state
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
                locked_idx <= candidate_idx;
            end
        end
    end

endmodule