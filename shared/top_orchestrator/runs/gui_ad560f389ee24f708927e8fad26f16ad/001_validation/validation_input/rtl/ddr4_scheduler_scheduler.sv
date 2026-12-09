`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH = 4
) (
    input  logic                                          clk,
    input  logic                                          rst_n,
    input  logic [3:0]                                    bank_active,
    input  logic [39:0]                                   bank_open_row,
    input  logic                                          cmd_ready,
    input  logic                                          ref_req,
    input  logic [DEPTH*51-1:0]                           req_array,
    input  logic [DEPTH-1:0]                              req_valid,
    input  logic                                          timing_ok,
    output logic                                          issue_ref,
    output logic                                          issue_txn,
    output logic                                          issue_valid,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int NUM_BANKS     = 4;
    localparam int BANK_WIDTH    = 2;
    localparam int ROW_WIDTH     = 10;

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
    // Internal signal declarations
    // ------------------------------------------------------------------
    request_t                  req_q          [DEPTH];
    logic [ROW_WIDTH-1:0]      open_row_q     [NUM_BANKS];
    logic [DEPTH-1:0]          row_hit;

    logic                      hit_found;
    logic [SEL_WIDTH-1:0]      hit_idx;
    logic                      val_found;
    logic [SEL_WIDTH-1:0]      val_idx;

    logic                      candidate_valid;
    logic [SEL_WIDTH-1:0]      candidate_idx;
    logic                      candidate_success;
    logic                      candidate_blocked;

    logic                      sel_valid;
    logic [SEL_WIDTH-1:0]      sel_index;

    logic                      successful_issue;

    logic                      locked;
    logic [SEL_WIDTH-1:0]      locked_idx;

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
            open_row_q[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        logic [BANK_WIDTH-1:0] bank_sel;
        row_hit = {DEPTH{1'b0}};
        for (int h = 0; h < DEPTH; h++) begin
            bank_sel   = req_q[h].bank;
            row_hit[h] = req_valid[h] && bank_active[bank_sel] &&
                         (open_row_q[bank_sel] == req_q[h].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest row-hit index, else lowest valid index
    // ------------------------------------------------------------------
    always_comb begin
        hit_found = 1'b0;
        hit_idx   = {SEL_WIDTH{1'b0}};
        val_found = 1'b0;
        val_idx   = {SEL_WIDTH{1'b0}};
        for (int s = 0; s < DEPTH; s++) begin
            if (!hit_found && row_hit[s]) begin
                hit_found = 1'b1;
                hit_idx   = SEL_WIDTH'(s);
            end
            if (!val_found && req_valid[s]) begin
                val_found = 1'b1;
                val_idx   = SEL_WIDTH'(s);
            end
        end

        if (hit_found) begin
            candidate_valid = 1'b1;
            candidate_idx   = hit_idx;
        end else if (val_found) begin
            candidate_valid = 1'b1;
            candidate_idx   = val_idx;
        end else begin
            candidate_valid = 1'b0;
            candidate_idx   = {SEL_WIDTH{1'b0}};
        end
    end

    // ------------------------------------------------------------------
    // Effective selection (locked selection holds while blocked)
    // ------------------------------------------------------------------
    always_comb begin
        if (locked) begin
            sel_index = locked_idx;
            sel_valid = req_valid[locked_idx];
        end else begin
            sel_index = candidate_idx;
            sel_valid = candidate_valid;
        end
    end

    // ------------------------------------------------------------------
    // Issue decisions (refresh has priority)
    // ------------------------------------------------------------------
    always_comb begin
        sel_idx           = sel_index;
        issue_valid       = sel_valid;
        issue_ref         = ref_req && cmd_ready && timing_ok;
        issue_txn         = sel_valid && cmd_ready && timing_ok && !ref_req &&
                            !(ref_req && cmd_ready && timing_ok);
        successful_issue  = sel_valid && cmd_ready && timing_ok && !ref_req &&
                            !(ref_req && cmd_ready && timing_ok);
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
                locked_idx <= candidate_idx;
            end
        end
    end

endmodule