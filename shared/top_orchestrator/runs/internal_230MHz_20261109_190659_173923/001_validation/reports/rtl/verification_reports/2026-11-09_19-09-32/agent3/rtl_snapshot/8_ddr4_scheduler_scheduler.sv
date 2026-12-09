`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic [NUM_BANKS-1:0]                            bank_active,
    input  logic [NUM_BANKS*10-1:0]                         bank_open_row,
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

    request_t                   reqs      [DEPTH];
    logic [ROW_WIDTH-1:0]       open_row  [NUM_BANKS];
    logic [DEPTH-1:0]           row_hit;

    logic                       any_row_hit;
    logic [SEL_WIDTH-1:0]       row_hit_idx;
    logic                       any_valid;
    logic [SEL_WIDTH-1:0]       valid_idx;

    logic                       candidate_valid;
    logic [SEL_WIDTH-1:0]       candidate_idx;
    logic                       candidate_success;
    logic                       candidate_blocked;

    logic                       successful_issue;

    logic                       locked;
    logic [SEL_WIDTH-1:0]       locked_idx;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            reqs[i] = req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
    end

    always_comb begin
        for (int j = 0; j < NUM_BANKS; j++) begin
            open_row[j] = bank_open_row[j*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int k = 0; k < DEPTH; k++) begin
            row_hit[k] = req_valid[k] &&
                         bank_active[reqs[k].bank] &&
                         (open_row[reqs[k].bank] == reqs[k].row);
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index row-hit selection
    // ------------------------------------------------------------------
    always_comb begin
        any_row_hit = 1'b0;
        row_hit_idx = {SEL_WIDTH{1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            if (!any_row_hit && row_hit[m]) begin
                any_row_hit = 1'b1;
                row_hit_idx = SEL_WIDTH'(m);
            end
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index valid fallback selection
    // ------------------------------------------------------------------
    always_comb begin
        any_valid = 1'b0;
        valid_idx = {SEL_WIDTH{1'b0}};
        for (int n = 0; n < DEPTH; n++) begin
            if (!any_valid && req_valid[n]) begin
                any_valid = 1'b1;
                valid_idx = SEL_WIDTH'(n);
            end
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection
    // ------------------------------------------------------------------
    always_comb begin
        candidate_valid = any_row_hit || any_valid;
        candidate_idx   = any_row_hit ? row_hit_idx : valid_idx;
    end

    // ------------------------------------------------------------------
    // Selected index / issue validity (locked selection holds stable)
    // ------------------------------------------------------------------
    always_comb begin
        if (locked) begin
            sel_idx     = locked_idx;
            issue_valid = req_valid[locked_idx];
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
    // Selection lock state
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
            end else begin
                if (candidate_blocked) begin
                    locked     <= 1'b1;
                    locked_idx <= candidate_idx;
                end
            end
        end
    end

endmodule