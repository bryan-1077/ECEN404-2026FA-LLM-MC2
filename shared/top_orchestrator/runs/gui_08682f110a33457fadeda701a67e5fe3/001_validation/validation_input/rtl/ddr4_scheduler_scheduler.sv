`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic [NUM_BANKS-1:0]                            bank_active,
    input  logic [(NUM_BANKS*10)-1:0]                       bank_open_row,
    input  logic                                            cmd_ready,
    input  logic                                            ref_req,
    input  logic [(DEPTH*51)-1:0]                           req_array,
    input  logic [DEPTH-1:0]                                req_valid,
    input  logic                                            timing_ok,
    output logic                                            issue_valid,
    output logic                                            issue_ref,
    output logic                                            issue_txn,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0]   sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int BANK_WIDTH    = 2;
    localparam int ROW_WIDTH     = 10;

    // ------------------------------------------------------------------
    // Request payload type (bank, row, col, is_write, wdata) == 51 bits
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
    request_t             req_unpacked [DEPTH];
    logic [DEPTH-1:0]     row_hit;

    logic                 cand_valid;
    logic [SEL_WIDTH-1:0] cand_idx;

    logic                 locked;
    logic [SEL_WIDTH-1:0] locked_idx;

    logic                 candidate_valid;
    logic                 candidate_success;
    logic                 candidate_blocked;
    logic                 successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed request vector into request_t entries
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_unpacked[i] = req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // row_hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int b = 0; b < DEPTH; b++) begin
            row_hit[b] = req_valid[b]
                         && bank_active[req_unpacked[b].bank]
                         && (bank_open_row[(int'(req_unpacked[b].bank) * ROW_WIDTH) +: ROW_WIDTH]
                             == req_unpacked[b].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        cand_valid = 1'b0;
        cand_idx   = {SEL_WIDTH{1'b0}};
        for (int r = 0; r < DEPTH; r++) begin
            if (!cand_valid && row_hit[r]) begin
                cand_valid = 1'b1;
                cand_idx   = SEL_WIDTH'(r);
            end
        end
        if (!cand_valid) begin
            for (int v = 0; v < DEPTH; v++) begin
                if (!cand_valid && req_valid[v]) begin
                    cand_valid = 1'b1;
                    cand_idx   = SEL_WIDTH'(v);
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // Selected index / issue_valid
    // ------------------------------------------------------------------
    always_comb begin
        if (locked) begin
            sel_idx     = locked_idx;
            issue_valid = req_valid[locked_idx];
        end else begin
            sel_idx     = cand_idx;
            issue_valid = cand_valid;
        end
    end

    // ------------------------------------------------------------------
    // Issue decisions (refresh has priority, mutually exclusive)
    // ------------------------------------------------------------------
    always_comb begin
        issue_ref        = ref_req && cmd_ready && timing_ok;
        issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

    // ------------------------------------------------------------------
    // Candidate status for lock acquisition
    // ------------------------------------------------------------------
    always_comb begin
        candidate_valid   = !locked && cand_valid;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // ------------------------------------------------------------------
    // Lock state (synchronous active-low reset)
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