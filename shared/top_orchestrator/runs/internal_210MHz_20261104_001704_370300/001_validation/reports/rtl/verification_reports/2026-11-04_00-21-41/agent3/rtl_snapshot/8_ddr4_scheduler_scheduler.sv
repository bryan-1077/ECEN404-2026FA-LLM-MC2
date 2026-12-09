`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic                                       clk,
    input  logic                                       rst_n,
    input  logic [NUM_BANKS-1:0]                       bank_active,
    input  logic [(NUM_BANKS*10)-1:0]                  bank_open_row,
    input  logic                                       cmd_ready,
    input  logic                                       ref_req,
    input  logic [(DEPTH*51)-1:0]                      req_array,
    input  logic [DEPTH-1:0]                           req_valid,
    input  logic                                       timing_ok,
    output logic [(((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1):0] sel_idx,
    output logic                                       issue_valid,
    output logic                                       issue_ref,
    output logic                                       issue_txn
);

    // ------------------------------------------------------------------
    // Local parameters (internal use)
    // ------------------------------------------------------------------
    localparam int BANK_WIDTH    = 2;
    localparam int ROW_WIDTH     = 10;
    localparam int COL_WIDTH     = 6;
    localparam int DATA_WIDTH    = 32;
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    // ------------------------------------------------------------------
    // Request payload type (packed, REQUEST_WIDTH bits)
    // ------------------------------------------------------------------
    typedef struct packed {
        logic [BANK_WIDTH-1:0] bank;
        logic [ROW_WIDTH-1:0]  row;
        logic [COL_WIDTH-1:0]  col;
        logic                  is_write;
        logic [DATA_WIDTH-1:0] wdata;
    } request_t;

    // ------------------------------------------------------------------
    // Internal signals
    // ------------------------------------------------------------------
    request_t                 req_q      [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row_q [NUM_BANKS];
    logic [DEPTH-1:0]         row_hit;

    logic                     any_row_hit;
    logic [SEL_WIDTH-1:0]     row_hit_idx;
    logic                     any_valid;
    logic [SEL_WIDTH-1:0]     first_valid_idx;

    logic                     new_sel_valid;
    logic [SEL_WIDTH-1:0]     new_sel_idx;

    logic                     lock_valid;
    logic [SEL_WIDTH-1:0]     lock_idx;

    logic [SEL_WIDTH-1:0]     candidate_idx;
    logic                     candidate_valid;
    logic                     candidate_success;
    logic                     candidate_blocked;
    logic                     successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_q[i] = request_t'(req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH]);
        end
    end

    // ------------------------------------------------------------------
    // Unpack open-row vector per bank
    // ------------------------------------------------------------------
    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row_q[b] = bank_open_row[(b*ROW_WIDTH) +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            row_hit[j] = req_valid[j]
                      && bank_active[req_q[j].bank]
                      && (open_row_q[req_q[j].bank] == req_q[j].row);
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index row-hit scan (ascending order)
    // ------------------------------------------------------------------
    always_comb begin
        any_row_hit = 1'b0;
        row_hit_idx = {SEL_WIDTH{1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            if (row_hit[k] && !any_row_hit) begin
                any_row_hit = 1'b1;
                row_hit_idx = SEL_WIDTH'(k);
            end
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index valid scan (ascending order)
    // ------------------------------------------------------------------
    always_comb begin
        any_valid       = 1'b0;
        first_valid_idx = {SEL_WIDTH{1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            if (req_valid[m] && !any_valid) begin
                any_valid       = 1'b1;
                first_valid_idx = SEL_WIDTH'(m);
            end
        end
    end

    // ------------------------------------------------------------------
    // New (unlocked) selection: row-hit first, else first valid
    // ------------------------------------------------------------------
    always_comb begin
        new_sel_valid = any_row_hit || any_valid;
        new_sel_idx   = any_row_hit ? row_hit_idx : first_valid_idx;
    end

    // ------------------------------------------------------------------
    // Candidate selection (locked selection holds stable)
    // ------------------------------------------------------------------
    always_comb begin
        if (lock_valid) begin
            candidate_idx   = lock_idx;
            candidate_valid = req_valid[lock_idx];
        end else begin
            candidate_idx   = new_sel_idx;
            candidate_valid = new_sel_valid;
        end
    end

    // ------------------------------------------------------------------
    // Outputs and arbitration
    // ------------------------------------------------------------------
    always_comb begin
        sel_idx     = candidate_idx;
        issue_valid = candidate_valid;

        issue_ref   = ref_req && cmd_ready && timing_ok;
        issue_txn   = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    // ------------------------------------------------------------------
    // Selection lock state
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            lock_valid <= 1'b0;
            lock_idx   <= {SEL_WIDTH{1'b0}};
        end else begin
            if (lock_valid) begin
                if (successful_issue) begin
                    lock_valid <= 1'b0;
                    lock_idx   <= {SEL_WIDTH{1'b0}};
                end else begin
                    lock_valid <= lock_valid;
                    lock_idx   <= lock_idx;
                end
            end else begin
                if (candidate_blocked) begin
                    lock_valid <= 1'b1;
                    lock_idx   <= new_sel_idx;
                end else begin
                    lock_valid <= 1'b0;
                    lock_idx   <= {SEL_WIDTH{1'b0}};
                end
            end
        end
    end

endmodule