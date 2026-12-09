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
    input  logic [DEPTH*51-1:0]                             req_array,
    input  logic [DEPTH-1:0]                                req_valid,
    input  logic                                            ref_req,
    input  logic                                            cmd_ready,
    input  logic                                            timing_ok,
    output logic                                            issue_valid,
    output logic                                            issue_txn,
    output logic                                            issue_ref,
    output logic [(((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1):0] sel_idx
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

    // Unpacked view of the request queue payloads
    request_t                  req_unpacked [DEPTH];
    logic [DEPTH-1:0]          row_hit;

    logic                      any_row_hit;
    logic [SEL_WIDTH-1:0]      row_hit_idx;
    logic                      any_valid;
    logic [SEL_WIDTH-1:0]      first_valid_idx;

    logic                      candidate_valid;
    logic [SEL_WIDTH-1:0]      candidate_idx;
    logic                      candidate_success;
    logic                      candidate_blocked;

    logic                      locked_q;
    logic [SEL_WIDTH-1:0]      locked_idx_q;

    logic                      successful_issue;

    // ---------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ---------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_unpacked[i] = request_t'(req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH]);
        end
    end

    // ---------------------------------------------------------------
    // Row-hit computation
    // ---------------------------------------------------------------
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            row_hit[j] = req_valid[j]
                      && bank_active[req_unpacked[j].bank]
                      && (bank_open_row[req_unpacked[j].bank*ROW_WIDTH +: ROW_WIDTH]
                          == req_unpacked[j].row);
        end
    end

    // ---------------------------------------------------------------
    // Lowest-index row-hit selection (ascending scan)
    // ---------------------------------------------------------------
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

    // ---------------------------------------------------------------
    // Lowest-index valid selection (fallback, ascending scan)
    // ---------------------------------------------------------------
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

    // ---------------------------------------------------------------
    // Candidate (unlocked) selection
    // ---------------------------------------------------------------
    always_comb begin
        if (any_row_hit) begin
            candidate_idx   = row_hit_idx;
            candidate_valid = 1'b1;
        end else begin
            candidate_idx   = first_valid_idx;
            candidate_valid = any_valid;
        end
    end

    // ---------------------------------------------------------------
    // Outputs: selected index / validity / issue strobes
    // ---------------------------------------------------------------
    always_comb begin
        if (locked_q) begin
            sel_idx     = locked_idx_q;
            issue_valid = req_valid[locked_idx_q];
        end else begin
            sel_idx     = candidate_idx;
            issue_valid = candidate_valid;
        end
    end

    always_comb begin
        issue_ref        = ref_req && cmd_ready && timing_ok;
        issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    always_comb begin
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // ---------------------------------------------------------------
    // Lock state: hold selection until successful transaction issue
    // ---------------------------------------------------------------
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
            end else if (candidate_blocked) begin
                locked_q     <= 1'b1;
                locked_idx_q <= candidate_idx;
            end else begin
                locked_q     <= 1'b0;
                locked_idx_q <= locked_idx_q;
            end
        end
    end

endmodule