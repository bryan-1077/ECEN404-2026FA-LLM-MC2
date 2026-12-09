`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic [NUM_BANKS-1:0]      bank_active,
    input  logic [NUM_BANKS*10-1:0]   bank_open_row,
    input  logic                      clk,
    input  logic                      cmd_ready,
    output logic                      issue_ref,
    output logic                      issue_txn,
    output logic                      issue_valid,
    input  logic                      ref_req,
    input  logic [DEPTH*51-1:0]       req_array,
    input  logic [DEPTH-1:0]          req_valid,
    input  logic                      rst_n,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx,
    input  logic                      timing_ok
);

    // ---------------------------------------------------------------------
    // Local parameters
    // ---------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ROW_WIDTH     = 10;
    localparam int BANK_WIDTH    = 2;

    // ---------------------------------------------------------------------
    // Request payload type
    // ---------------------------------------------------------------------
    typedef struct packed {
        logic [BANK_WIDTH-1:0] bank;
        logic [ROW_WIDTH-1:0]  row;
        logic [5:0]            col;
        logic                  is_write;
        logic [31:0]           wdata;
    } request_t;

    // ---------------------------------------------------------------------
    // Internal signals
    // ---------------------------------------------------------------------
    request_t                 req_s      [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row   [NUM_BANKS];
    logic [DEPTH-1:0]         row_hit;

    logic                     any_hit;
    logic [SEL_WIDTH-1:0]     first_hit_idx;
    logic                     any_valid;
    logic [SEL_WIDTH-1:0]     first_valid_idx;

    logic [SEL_WIDTH-1:0]     unlocked_sel_idx;

    logic                     locked_q;
    logic [SEL_WIDTH-1:0]     locked_idx_q;

    logic                     candidate_valid;
    logic                     candidate_success;
    logic                     candidate_blocked;
    logic                     successful_issue;

    // ---------------------------------------------------------------------
    // Unpack packed vector ports into internal representations
    // ---------------------------------------------------------------------
    always_comb begin
        for (int u = 0; u < DEPTH; u++) begin
            req_s[u] = req_array[u*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
        for (int v = 0; v < NUM_BANKS; v++) begin
            open_row[v] = bank_open_row[v*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ---------------------------------------------------------------------
    // Row-hit computation
    // ---------------------------------------------------------------------
    always_comb begin
        row_hit = '0;
        for (int h = 0; h < DEPTH; h++) begin
            row_hit[h] = req_valid[h]
                       && bank_active[req_s[h].bank]
                       && (open_row[req_s[h].bank] == req_s[h].row);
        end
    end

    // ---------------------------------------------------------------------
    // Lowest-index row-hit scan (ascending order)
    // ---------------------------------------------------------------------
    always_comb begin
        any_hit       = 1'b0;
        first_hit_idx = '0;
        for (int i = 0; i < DEPTH; i++) begin
            if (row_hit[i] && !any_hit) begin
                any_hit       = 1'b1;
                first_hit_idx = SEL_WIDTH'(i);
            end
        end
    end

    // ---------------------------------------------------------------------
    // Lowest-index valid scan (ascending order) - fallback
    // ---------------------------------------------------------------------
    always_comb begin
        any_valid       = 1'b0;
        first_valid_idx = '0;
        for (int j = 0; j < DEPTH; j++) begin
            if (req_valid[j] && !any_valid) begin
                any_valid       = 1'b1;
                first_valid_idx = SEL_WIDTH'(j);
            end
        end
    end

    // ---------------------------------------------------------------------
    // Selection: locked index holds; otherwise row-hit first, then valid
    // ---------------------------------------------------------------------
    always_comb begin
        unlocked_sel_idx = any_hit ? first_hit_idx : first_valid_idx;
        sel_idx          = locked_q ? locked_idx_q : unlocked_sel_idx;
        candidate_valid  = locked_q ? req_valid[locked_idx_q] : any_valid;
    end

    // ---------------------------------------------------------------------
    // Issue decode (refresh has priority, mutually exclusive)
    // ---------------------------------------------------------------------
    always_comb begin
        issue_valid       = candidate_valid;
        issue_ref         = ref_req && cmd_ready && timing_ok;
        issue_txn         = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // ---------------------------------------------------------------------
    // Lock state (synchronous active-low reset)
    // ---------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            locked_q     <= 1'b0;
            locked_idx_q <= '0;
        end else if (successful_issue) begin
            locked_q     <= 1'b0;
            locked_idx_q <= '0;
        end else if (!locked_q && candidate_blocked) begin
            locked_q     <= 1'b1;
            locked_idx_q <= unlocked_sel_idx;
        end else begin
            locked_q     <= locked_q;
            locked_idx_q <= locked_idx_q;
        end
    end

endmodule