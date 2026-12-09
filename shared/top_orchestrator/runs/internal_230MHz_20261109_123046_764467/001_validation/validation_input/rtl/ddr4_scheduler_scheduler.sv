`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    clk,
    rst_n,
    bank_active,
    bank_open_row,
    cmd_ready,
    ref_req,
    req_array,
    req_valid,
    timing_ok,
    issue_ref,
    issue_txn,
    issue_valid,
    sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters (declared before use in port declarations)
    // ------------------------------------------------------------------
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int REQUEST_WIDTH = 51;
    localparam int ROW_WIDTH     = 10;

    // ------------------------------------------------------------------
    // Port declarations (non-ANSI)
    // ------------------------------------------------------------------
    input  logic                 clk;
    input  logic                 rst_n;
    input  logic [3:0]           bank_active;
    input  logic [39:0]          bank_open_row;
    input  logic                 cmd_ready;
    input  logic                 ref_req;
    input  logic [203:0]         req_array;
    input  logic [3:0]           req_valid;
    input  logic                 timing_ok;
    output logic                 issue_ref;
    output logic                 issue_txn;
    output logic                 issue_valid;
    output logic [SEL_WIDTH-1:0] sel_idx;

    // ------------------------------------------------------------------
    // Request payload type (packed, 51 bits)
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
    request_t                   req_q       [DEPTH];
    logic [ROW_WIDTH-1:0]       open_row    [NUM_BANKS];
    logic [DEPTH-1:0]           row_hit;

    logic                       any_row_hit;
    logic                       any_valid;
    logic [SEL_WIDTH-1:0]       row_hit_idx;
    logic [SEL_WIDTH-1:0]       first_valid_idx;

    logic [SEL_WIDTH-1:0]       cand_idx;
    logic                       cand_present;

    logic                       locked;
    logic [SEL_WIDTH-1:0]       locked_idx;

    logic [SEL_WIDTH-1:0]       sel_idx_int;

    logic                       candidate_valid;
    logic                       candidate_success;
    logic                       candidate_blocked;
    logic                       successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_q[i] = request_t'(req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH]);
        end
    end

    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[(b*ROW_WIDTH) +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int h = 0; h < DEPTH; h++) begin
            row_hit[h] = req_valid[h]
                         && bank_active[req_q[h].bank]
                         && (open_row[req_q[h].bank] == req_q[h].row);
        end
    end

    // ------------------------------------------------------------------
    // Selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        any_row_hit     = 1'b0;
        row_hit_idx     = {SEL_WIDTH{1'b0}};
        any_valid       = 1'b0;
        first_valid_idx = {SEL_WIDTH{1'b0}};

        for (int s = 0; s < DEPTH; s++) begin
            if (row_hit[s] && !any_row_hit) begin
                any_row_hit = 1'b1;
                row_hit_idx = SEL_WIDTH'(s);
            end
            if (req_valid[s] && !any_valid) begin
                any_valid       = 1'b1;
                first_valid_idx = SEL_WIDTH'(s);
            end
        end

        cand_present = any_row_hit || any_valid;
        cand_idx     = any_row_hit ? row_hit_idx : first_valid_idx;
    end

    // ------------------------------------------------------------------
    // Selected index / issue validity
    // ------------------------------------------------------------------
    always_comb begin
        if (locked) begin
            sel_idx_int = locked_idx;
            issue_valid = req_valid[locked_idx];
        end else begin
            sel_idx_int = cand_idx;
            issue_valid = cand_present;
        end
    end

    always_comb begin
        sel_idx = sel_idx_int;
    end

    // ------------------------------------------------------------------
    // Issue generation (refresh has priority)
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref        = ref_req && cmd_ready && timing_ok;
        issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    // ------------------------------------------------------------------
    // Lock acquisition conditions (unlocked candidate only)
    // ------------------------------------------------------------------
    always_comb begin
        candidate_valid   = !locked && cand_present;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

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
                locked_idx <= cand_idx;
            end
        end
    end

endmodule