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
    output logic                                            issue_txn,
    output logic                                            issue_ref,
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

    // ------------------------------------------------------------------
    // Internal helper signals
    // ------------------------------------------------------------------
    request_t                  reqs       [DEPTH];
    logic [ROW_WIDTH-1:0]      open_row   [NUM_BANKS];
    logic [DEPTH-1:0]          row_hit;

    logic                      hit_found;
    logic [SEL_WIDTH-1:0]      hit_idx;
    logic                      val_found;
    logic [SEL_WIDTH-1:0]      val_idx;

    logic                      candidate_valid;
    logic [SEL_WIDTH-1:0]      candidate_idx;
    logic                      candidate_success;
    logic                      candidate_blocked;

    logic                      locked_q;
    logic [SEL_WIDTH-1:0]      locked_idx_q;

    logic                      successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            reqs[i] = req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH];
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
        for (int h = 0; h < DEPTH; h++) begin
            row_hit[h] = req_valid[h]
                      && bank_active[reqs[h].bank]
                      && (open_row[reqs[h].bank] == reqs[h].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        hit_found = 1'b0;
        hit_idx   = '0;
        val_found = 1'b0;
        val_idx   = '0;
        for (int s = 0; s < DEPTH; s++) begin
            if (row_hit[s] && !hit_found) begin
                hit_found = 1'b1;
                hit_idx   = SEL_WIDTH'(s);
            end
            if (req_valid[s] && !val_found) begin
                val_found = 1'b1;
                val_idx   = SEL_WIDTH'(s);
            end
        end
    end

    always_comb begin
        candidate_valid = hit_found || val_found;
        candidate_idx   = hit_found ? hit_idx : val_idx;
    end

    // ------------------------------------------------------------------
    // Selected index / validity (locked selection has precedence)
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
    // Issue outputs (refresh has priority, mutually exclusive)
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref        = ref_req && cmd_ready && timing_ok;
        issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    // ------------------------------------------------------------------
    // Lock acquisition conditions
    // ------------------------------------------------------------------
    always_comb begin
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
        end else if (locked_q) begin
            if (successful_issue) begin
                locked_q     <= 1'b0;
                locked_idx_q <= '0;
            end else begin
                locked_q     <= locked_q;
                locked_idx_q <= locked_idx_q;
            end
        end else if (candidate_blocked) begin
            locked_q     <= 1'b1;
            locked_idx_q <= candidate_idx;
        end else begin
            locked_q     <= 1'b0;
            locked_idx_q <= '0;
        end
    end

endmodule