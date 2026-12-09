`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic [3:0]   bank_active,
    input  logic [39:0]  bank_open_row,
    input  logic         cmd_ready,
    input  logic         ref_req,
    input  logic [203:0] req_array,
    input  logic [3:0]   req_valid,
    input  logic         timing_ok,
    output logic [1:0]   sel_idx,
    output logic         issue_valid,
    output logic         issue_ref,
    output logic         issue_txn
);

    localparam int REQUEST_WIDTH  = 51;
    localparam int SEL_WIDTH      = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ROW_WIDTH      = 10;
    localparam int SEL_PORT_WIDTH = 2;

    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // Unpacked views of the packed input ports
    request_t                  req_unpacked [DEPTH];
    logic [ROW_WIDTH-1:0]      open_row     [NUM_BANKS];

    // Row-hit computation
    logic [DEPTH-1:0]          row_hit;

    // Selection helpers
    logic                      any_row_hit;
    logic                      any_valid;
    logic [SEL_WIDTH-1:0]      row_hit_idx;
    logic [SEL_WIDTH-1:0]      first_valid_idx;
    logic [SEL_WIDTH-1:0]      cand_idx;
    logic                      cand_valid;

    // Selected index (SEL_WIDTH-wide internal representation)
    logic [SEL_WIDTH-1:0]      sel_idx_int;

    // Lock state
    logic                      locked_q;
    logic [SEL_WIDTH-1:0]      locked_idx_q;

    // Issue decision helpers
    logic                      candidate_valid;
    logic                      candidate_success;
    logic                      candidate_blocked;
    logic                      successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_unpacked[i] = req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Unpack packed open-row vector per bank
    // ------------------------------------------------------------------
    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit detection
    // ------------------------------------------------------------------
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            row_hit[j] = req_valid[j]
                      && bank_active[req_unpacked[j].bank]
                      && (open_row[req_unpacked[j].bank] == req_unpacked[j].row);
        end
    end

    // ------------------------------------------------------------------
    // Ascending-order scan: lowest row-hit index, lowest valid index
    // ------------------------------------------------------------------
    always_comb begin
        any_row_hit     = 1'b0;
        any_valid       = 1'b0;
        row_hit_idx     = {SEL_WIDTH{1'b0}};
        first_valid_idx = {SEL_WIDTH{1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            if (row_hit[k] && !any_row_hit) begin
                any_row_hit = 1'b1;
                row_hit_idx = SEL_WIDTH'(k);
            end
            if (req_valid[k] && !any_valid) begin
                any_valid       = 1'b1;
                first_valid_idx = SEL_WIDTH'(k);
            end
        end
    end

    always_comb begin
        cand_idx   = any_row_hit ? row_hit_idx : first_valid_idx;
        cand_valid = any_valid;
    end

    // ------------------------------------------------------------------
    // Selected index / validity (locked selection holds stable)
    // ------------------------------------------------------------------
    always_comb begin
        if (locked_q) begin
            sel_idx_int = locked_idx_q;
            issue_valid = req_valid[locked_idx_q];
        end else begin
            sel_idx_int = cand_idx;
            issue_valid = cand_valid;
        end
    end

    // Drive the declared selected-index port with an explicit width-matched cast
    always_comb begin
        sel_idx = SEL_PORT_WIDTH'(sel_idx_int);
    end

    // ------------------------------------------------------------------
    // Issue outputs: refresh has priority, mutually exclusive with txn
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref = ref_req && cmd_ready && timing_ok;
        issue_txn = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    always_comb begin
        candidate_valid   = issue_valid;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    // ------------------------------------------------------------------
    // Lock state: acquire on blocked unlocked candidate, clear on success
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
                    locked_idx_q <= cand_idx;
                end
            end
        end
    end

endmodule