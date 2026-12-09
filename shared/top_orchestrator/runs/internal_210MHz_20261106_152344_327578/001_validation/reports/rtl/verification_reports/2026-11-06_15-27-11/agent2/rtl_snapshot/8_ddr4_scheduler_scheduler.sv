`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic [NUM_BANKS-1:0]                            bank_active,
    input  logic [(NUM_BANKS*10)-1:0]                       bank_open_row,
    input  logic                                            cmd_ready,
    input  logic                                            ref_req,
    input  logic [(DEPTH*51)-1:0]                           req_array,
    input  logic [DEPTH-1:0]                                req_valid,
    input  logic                                            timing_ok,
    output logic                                            issue_ref,
    output logic                                            issue_txn,
    output logic                                            issue_valid,
    output logic [(((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1):0] sel_idx
);

    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ROW_WIDTH     = 10;

    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // Unpacked view of the request queue payloads
    request_t                     req_q   [DEPTH];
    logic [ROW_WIDTH-1:0]         open_row[NUM_BANKS];

    logic [DEPTH-1:0]             row_hit;

    logic                         any_row_hit;
    logic                         any_valid;
    logic [SEL_WIDTH-1:0]         row_hit_idx;
    logic [SEL_WIDTH-1:0]         valid_idx;
    logic [SEL_WIDTH-1:0]         cand_idx;

    logic                         candidate_valid;
    logic                         candidate_success;
    logic                         candidate_blocked;

    logic                         locked;
    logic [SEL_WIDTH-1:0]         locked_idx;

    logic                         sel_valid;
    logic                         successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_q[i] = req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
    end

    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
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
    // Lowest-index row-hit selection (ascending scan)
    // ------------------------------------------------------------------
    always_comb begin
        any_row_hit = 1'b0;
        row_hit_idx = {SEL_WIDTH{1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            if (!any_row_hit && row_hit[k]) begin
                any_row_hit = 1'b1;
                row_hit_idx = SEL_WIDTH'(k);
            end
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index valid fallback (ascending scan)
    // ------------------------------------------------------------------
    always_comb begin
        any_valid = 1'b0;
        valid_idx = {SEL_WIDTH{1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            if (!any_valid && req_valid[m]) begin
                any_valid = 1'b1;
                valid_idx = SEL_WIDTH'(m);
            end
        end
    end

    // ------------------------------------------------------------------
    // Candidate / selection and issue decisions
    // ------------------------------------------------------------------
    always_comb begin
        cand_idx        = any_row_hit ? row_hit_idx : valid_idx;
        candidate_valid = any_row_hit || any_valid;

        sel_valid       = locked ? req_valid[locked_idx] : candidate_valid;

        sel_idx         = locked ? locked_idx : cand_idx;
        issue_valid     = sel_valid;

        issue_ref       = ref_req && cmd_ready && timing_ok;
        issue_txn       = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // ------------------------------------------------------------------
    // Selection lock state
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            locked     <= 1'b0;
            locked_idx <= {SEL_WIDTH{1'b0}};
        end else if (locked) begin
            if (successful_issue) begin
                locked <= 1'b0;
            end
        end else if (candidate_blocked) begin
            locked     <= 1'b1;
            locked_idx <= cand_idx;
        end
    end

endmodule