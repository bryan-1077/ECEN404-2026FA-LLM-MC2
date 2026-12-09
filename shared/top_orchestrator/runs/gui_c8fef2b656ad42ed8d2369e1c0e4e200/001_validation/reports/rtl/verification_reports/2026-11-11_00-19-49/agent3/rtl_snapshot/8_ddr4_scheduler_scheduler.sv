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
    localparam int BANK_WIDTH    = 2;

    // ------------------------------------------------------------------
    // Request payload type (51 bits total)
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
    request_t                  req_unpacked   [DEPTH];
    logic [ROW_WIDTH-1:0]      open_row_arr   [NUM_BANKS];
    logic [DEPTH-1:0]          row_hit;

    logic [SEL_WIDTH-1:0]      candidate_idx;
    logic                      candidate_valid;
    logic                      hit_found;
    logic                      valid_found;

    logic                      candidate_success;
    logic                      candidate_blocked;
    logic                      successful_issue;

    logic                      locked_q;
    logic [SEL_WIDTH-1:0]      locked_idx_q;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_unpacked[i] = request_t'(req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH]);
        end
    end

    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row_arr[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int k = 0; k < DEPTH; k++) begin
            row_hit[k] = req_valid[k]
                       && bank_active[req_unpacked[k].bank]
                       && (open_row_arr[req_unpacked[k].bank] == req_unpacked[k].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        candidate_idx   = {SEL_WIDTH{1'b0}};
        candidate_valid = 1'b0;
        hit_found       = 1'b0;
        valid_found     = 1'b0;

        for (int m = 0; m < DEPTH; m++) begin
            if (!hit_found && row_hit[m]) begin
                hit_found     = 1'b1;
                candidate_idx = SEL_WIDTH'(m);
            end
        end

        if (!hit_found) begin
            for (int n = 0; n < DEPTH; n++) begin
                if (!valid_found && req_valid[n]) begin
                    valid_found   = 1'b1;
                    candidate_idx = SEL_WIDTH'(n);
                end
            end
        end

        candidate_valid = hit_found || valid_found;
    end

    // ------------------------------------------------------------------
    // Selected index and validity (locking policy)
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
    // Issue decisions (refresh has priority)
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref        = ref_req && cmd_ready && timing_ok;
        issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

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
                end else begin
                    locked_q     <= locked_q;
                    locked_idx_q <= locked_idx_q;
                end
            end else if (candidate_blocked) begin
                locked_q     <= 1'b1;
                locked_idx_q <= candidate_idx;
            end else begin
                locked_q     <= 1'b0;
                locked_idx_q <= locked_idx_q;
            end
        end
    end

endmodule