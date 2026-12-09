`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH = 4,
    parameter int NUM_BANKS = 4,
    localparam int SEL_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
) (
    input  logic                 clk,
    input  logic                 rst_n,
    input  logic [3:0]           bank_active,
    input  logic [39:0]          bank_open_row,
    input  logic                 cmd_ready,
    input  logic                 ref_req,
    input  logic [203:0]         req_array,
    input  logic [3:0]           req_valid,
    input  logic                 timing_ok,
    output logic [SEL_WIDTH-1:0] sel_idx,
    output logic                 issue_valid,
    output logic                 issue_ref,
    output logic                 issue_txn
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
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
    request_t                   req_unpacked [DEPTH];
    logic [ROW_WIDTH-1:0]       open_row     [NUM_BANKS];
    logic [DEPTH-1:0]           row_hit;

    logic                       any_row_hit;
    logic                       any_valid;
    logic [SEL_WIDTH-1:0]       row_hit_idx;
    logic [SEL_WIDTH-1:0]       first_valid_idx;

    logic                       candidate_valid;
    logic [SEL_WIDTH-1:0]       candidate_idx;
    logic                       candidate_success;
    logic                       candidate_blocked;

    logic                       locked_q;
    logic [SEL_WIDTH-1:0]       locked_idx_q;

    logic                       successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_unpacked[i] = req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH];
        end
    end

    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[(b*ROW_WIDTH) +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation (ascending index order)
    // ------------------------------------------------------------------
    always_comb begin
        row_hit = {DEPTH{1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            row_hit[i] = req_valid[i]
                         && bank_active[req_unpacked[i].bank]
                         && (open_row[req_unpacked[i].bank] == req_unpacked[i].row);
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index row-hit selection (ascending scan, first match wins)
    // ------------------------------------------------------------------
    always_comb begin
        any_row_hit = 1'b0;
        row_hit_idx = {SEL_WIDTH{1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            if (!any_row_hit && row_hit[i]) begin
                any_row_hit = 1'b1;
                row_hit_idx = SEL_WIDTH'(i);
            end
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index valid fallback (ascending scan, first match wins)
    // ------------------------------------------------------------------
    always_comb begin
        any_valid       = 1'b0;
        first_valid_idx = {SEL_WIDTH{1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            if (!any_valid && req_valid[i]) begin
                any_valid       = 1'b1;
                first_valid_idx = SEL_WIDTH'(i);
            end
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection
    // ------------------------------------------------------------------
    always_comb begin
        candidate_valid = any_row_hit || any_valid;
        candidate_idx   = any_row_hit ? row_hit_idx : first_valid_idx;
    end

    // ------------------------------------------------------------------
    // Selection output (locked selection holds stable while blocked)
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
    // Issue decisions (refresh has priority; mutually exclusive)
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref = ref_req && cmd_ready && timing_ok;
        issue_txn = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    always_comb begin
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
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
            end else begin
                if (candidate_blocked) begin
                    locked_q     <= 1'b1;
                    locked_idx_q <= candidate_idx;
                end
            end
        end
    end

endmodule