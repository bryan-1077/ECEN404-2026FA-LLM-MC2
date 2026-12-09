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
    input  logic [DEPTH*51-1:0]                             req_array,
    input  logic [DEPTH-1:0]                                req_valid,
    input  logic                                            ref_req,
    input  logic                                            cmd_ready,
    input  logic                                            timing_ok,
    output logic                                            issue_valid,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0]   sel_idx,
    output logic                                            issue_ref,
    output logic                                            issue_txn
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int BANK_WIDTH    = 2;
    localparam int ROW_WIDTH     = 10;

    // ------------------------------------------------------------------
    // Request payload type
    // ------------------------------------------------------------------
    typedef struct packed {
        logic [BANK_WIDTH-1:0] bank;
        logic [ROW_WIDTH-1:0]  row;
        logic [5:0]            col;
        logic                  is_write;
        logic [31:0]           wdata;
    } request_t;

    // ------------------------------------------------------------------
    // Internal signals
    // ------------------------------------------------------------------
    request_t                 req_q      [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row_q [NUM_BANKS];
    logic [DEPTH-1:0]         row_hit;

    logic                     sel_found;
    logic [SEL_WIDTH-1:0]     sel_pick;

    logic                     locked_q;
    logic [SEL_WIDTH-1:0]     locked_idx_q;

    logic [SEL_WIDTH-1:0]     candidate_idx;
    logic                     candidate_valid;
    logic                     candidate_success;
    logic                     candidate_blocked;
    logic                     successful_issue;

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
            open_row_q[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int r = 0; r < DEPTH; r++) begin
            row_hit[r] = req_valid[r]
                      && bank_active[req_q[r].bank]
                      && (open_row_q[req_q[r].bank] == req_q[r].row);
        end
    end

    // ------------------------------------------------------------------
    // Selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        sel_found = 1'b0;
        sel_pick  = '0;
        for (int h = 0; h < DEPTH; h++) begin
            if (!sel_found && row_hit[h]) begin
                sel_found = 1'b1;
                sel_pick  = SEL_WIDTH'(h);
            end
        end
        if (!sel_found) begin
            for (int v = 0; v < DEPTH; v++) begin
                if (!sel_found && req_valid[v]) begin
                    sel_found = 1'b1;
                    sel_pick  = SEL_WIDTH'(v);
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // Candidate / locked selection
    // ------------------------------------------------------------------
    always_comb begin
        if (locked_q) begin
            candidate_idx   = locked_idx_q;
            candidate_valid = req_valid[locked_idx_q];
        end else begin
            candidate_idx   = sel_pick;
            candidate_valid = sel_found;
        end
    end

    always_comb begin
        sel_idx     = candidate_idx;
        issue_valid = candidate_valid;
    end

    // ------------------------------------------------------------------
    // Issue decisions (refresh has priority)
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref         = ref_req && cmd_ready && timing_ok;
        issue_txn         = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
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
            locked_idx_q <= '0;
        end else if (successful_issue) begin
            locked_q     <= 1'b0;
            locked_idx_q <= '0;
        end else if (!locked_q && candidate_blocked) begin
            locked_q     <= 1'b1;
            locked_idx_q <= candidate_idx;
        end else begin
            locked_q     <= locked_q;
            locked_idx_q <= locked_idx_q;
        end
    end

endmodule