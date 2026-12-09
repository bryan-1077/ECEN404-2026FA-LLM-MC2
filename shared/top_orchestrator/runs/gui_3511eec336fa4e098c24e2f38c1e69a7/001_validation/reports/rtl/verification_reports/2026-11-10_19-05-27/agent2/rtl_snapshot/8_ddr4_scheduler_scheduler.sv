`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4,
    parameter int ROW_WIDTH = 10
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic [NUM_BANKS-1:0]                            bank_active,
    input  logic [NUM_BANKS*ROW_WIDTH-1:0]                  bank_open_row,
    input  logic                                            cmd_ready,
    input  logic                                            ref_req,
    input  logic [DEPTH*51-1:0]                             req_array,
    input  logic [DEPTH-1:0]                                req_valid,
    input  logic                                            timing_ok,
    output logic                                            issue_ref,
    output logic                                            issue_txn,
    output logic                                            issue_valid,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0]   sel_idx
);

    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // Unpacked views of packed vector inputs
    request_t                 req_q [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row [NUM_BANKS];

    // Selection helpers
    logic [DEPTH-1:0]         row_hit;
    logic                     any_row_hit;
    logic                     any_valid;
    logic [SEL_WIDTH-1:0]     row_hit_idx;
    logic [SEL_WIDTH-1:0]     first_valid_idx;
    logic [SEL_WIDTH-1:0]     candidate_idx;
    logic                     candidate_valid;
    logic                     candidate_success;
    logic                     candidate_blocked;
    logic                     successful_issue;

    // Lock state
    logic                     locked;
    logic [SEL_WIDTH-1:0]     locked_idx;

    // Unpack request payload vector into request_t entries
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_q[i] = req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
    end

    // Unpack open-row vector per bank
    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // Row-hit computation
    always_comb begin
        row_hit = '0;
        for (int h = 0; h < DEPTH; h++) begin
            row_hit[h] = req_valid[h]
                         && bank_active[req_q[h].bank]
                         && (open_row[req_q[h].bank] == req_q[h].row);
        end
    end

    // Lowest-index row-hit scan (ascending index order, first match wins)
    always_comb begin
        any_row_hit = 1'b0;
        row_hit_idx = '0;
        for (int r = 0; r < DEPTH; r++) begin
            if (row_hit[r] && !any_row_hit) begin
                any_row_hit = 1'b1;
                row_hit_idx = SEL_WIDTH'(r);
            end
        end
    end

    // Lowest-index valid scan (ascending index order, first match wins)
    always_comb begin
        any_valid       = 1'b0;
        first_valid_idx = '0;
        for (int v = 0; v < DEPTH; v++) begin
            if (req_valid[v] && !any_valid) begin
                any_valid       = 1'b1;
                first_valid_idx = SEL_WIDTH'(v);
            end
        end
    end

    // Candidate selection and issue decision
    always_comb begin
        candidate_idx     = any_row_hit ? row_hit_idx : first_valid_idx;
        candidate_valid   = any_valid;

        sel_idx           = locked ? locked_idx : candidate_idx;
        issue_valid       = locked ? req_valid[locked_idx] : candidate_valid;

        issue_ref         = ref_req && cmd_ready && timing_ok;
        issue_txn         = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // Lock state update
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            locked     <= 1'b0;
            locked_idx <= '0;
        end else if (locked) begin
            if (successful_issue) begin
                locked     <= 1'b0;
                locked_idx <= '0;
            end
        end else if (candidate_blocked) begin
            locked     <= 1'b1;
            locked_idx <= candidate_idx;
        end
    end

endmodule