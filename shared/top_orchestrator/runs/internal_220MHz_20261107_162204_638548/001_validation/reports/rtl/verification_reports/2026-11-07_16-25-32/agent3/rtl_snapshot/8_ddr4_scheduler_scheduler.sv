`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler (
    input  logic         clk,
    input  logic         rst_n,
    input  logic [3:0]   bank_active,
    input  logic [39:0]  bank_open_row,
    input  logic [203:0] req_array,
    input  logic [3:0]   req_valid,
    input  logic         ref_req,
    input  logic         cmd_ready,
    input  logic         timing_ok,
    output logic [1:0]   sel_idx,
    output logic         issue_valid,
    output logic         issue_txn,
    output logic         issue_ref
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int DEPTH         = 4;
    localparam int NUM_BANKS     = 4;
    localparam int ROW_WIDTH     = 10;
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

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
    // Internal signal declarations
    // ------------------------------------------------------------------
    request_t                 reqs       [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row   [NUM_BANKS];
    logic [DEPTH-1:0]         row_hit;

    logic                     hit_found;
    logic [SEL_WIDTH-1:0]     hit_idx;
    logic                     valid_found;
    logic [SEL_WIDTH-1:0]     valid_idx;

    logic                     candidate_valid;
    logic [SEL_WIDTH-1:0]     candidate_idx;
    logic                     candidate_success;
    logic                     candidate_blocked;

    logic                     locked_valid;
    logic [SEL_WIDTH-1:0]     locked_idx;

    logic                     successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            reqs[i] = req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Unpack per-bank open row
    // ------------------------------------------------------------------
    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[(b*ROW_WIDTH) +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int k = 0; k < DEPTH; k++) begin
            row_hit[k] = req_valid[k]
                         && bank_active[reqs[k].bank]
                         && (open_row[reqs[k].bank] == reqs[k].row);
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index row-hit scan (ascending order)
    // ------------------------------------------------------------------
    always_comb begin
        hit_found = 1'b0;
        hit_idx   = {SEL_WIDTH{1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            if (!hit_found && row_hit[m]) begin
                hit_found = 1'b1;
                hit_idx   = SEL_WIDTH'(m);
            end
        end
    end

    // ------------------------------------------------------------------
    // Lowest-index valid scan (ascending order)
    // ------------------------------------------------------------------
    always_comb begin
        valid_found = 1'b0;
        valid_idx   = {SEL_WIDTH{1'b0}};
        for (int n = 0; n < DEPTH; n++) begin
            if (!valid_found && req_valid[n]) begin
                valid_found = 1'b1;
                valid_idx   = SEL_WIDTH'(n);
            end
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: row hit first, else lowest valid index
    // ------------------------------------------------------------------
    always_comb begin
        if (hit_found) begin
            candidate_valid = 1'b1;
            candidate_idx   = hit_idx;
        end else if (valid_found) begin
            candidate_valid = 1'b1;
            candidate_idx   = valid_idx;
        end else begin
            candidate_valid = 1'b0;
            candidate_idx   = {SEL_WIDTH{1'b0}};
        end
    end

    // ------------------------------------------------------------------
    // Selected index / issue outputs
    // ------------------------------------------------------------------
    always_comb begin
        if (locked_valid) begin
            sel_idx     = locked_idx;
            issue_valid = req_valid[locked_idx];
        end else begin
            sel_idx     = candidate_idx;
            issue_valid = candidate_valid;
        end
    end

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
            locked_valid <= 1'b0;
            locked_idx   <= {SEL_WIDTH{1'b0}};
        end else if (locked_valid) begin
            if (successful_issue) begin
                locked_valid <= 1'b0;
                locked_idx   <= {SEL_WIDTH{1'b0}};
            end
        end else if (candidate_blocked) begin
            locked_valid <= 1'b1;
            locked_idx   <= candidate_idx;
        end
    end

endmodule