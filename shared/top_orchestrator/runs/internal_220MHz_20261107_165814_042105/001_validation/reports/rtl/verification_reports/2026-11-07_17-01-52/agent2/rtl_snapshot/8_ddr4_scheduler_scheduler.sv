`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler (
    input  logic         clk,
    input  logic         rst_n,
    input  logic [3:0]   bank_active,
    input  logic [39:0]  bank_open_row,
    input  logic         cmd_ready,
    input  logic         ref_req,
    input  logic [203:0] req_array,
    input  logic [3:0]   req_valid,
    input  logic         timing_ok,
    output logic         issue_valid,
    output logic         issue_ref,
    output logic         issue_txn,
    output logic [1:0]   sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int DEPTH         = 4;
    localparam int NUM_BANKS     = 4;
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
    // Internal signals
    // ------------------------------------------------------------------
    request_t                 req_unpacked [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row     [NUM_BANKS];
    logic [DEPTH-1:0]         row_hit;

    logic                     cand_valid;
    logic [SEL_WIDTH-1:0]     cand_idx;
    logic                     cand_found_hit;
    logic                     cand_found_valid;

    logic                     locked_q;
    logic [SEL_WIDTH-1:0]     locked_idx_q;

    logic                     candidate_valid;
    logic                     candidate_success;
    logic                     candidate_blocked;
    logic                     successful_issue;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_unpacked[i] = request_t'(req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH]);
        end
    end

    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[(b*ROW_WIDTH) +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        row_hit = {DEPTH{1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            row_hit[k] = req_valid[k]
                       && bank_active[req_unpacked[k].bank]
                       && (open_row[req_unpacked[k].bank] == req_unpacked[k].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        cand_found_hit   = 1'b0;
        cand_found_valid = 1'b0;
        cand_idx         = {SEL_WIDTH{1'b0}};
        cand_valid       = 1'b0;

        for (int m = 0; m < DEPTH; m++) begin
            if (!cand_found_hit && row_hit[m]) begin
                cand_found_hit = 1'b1;
                cand_idx       = SEL_WIDTH'(m);
            end
        end

        if (!cand_found_hit) begin
            for (int n = 0; n < DEPTH; n++) begin
                if (!cand_found_valid && req_valid[n]) begin
                    cand_found_valid = 1'b1;
                    cand_idx         = SEL_WIDTH'(n);
                end
            end
        end

        cand_valid = cand_found_hit || cand_found_valid;
    end

    // ------------------------------------------------------------------
    // Selected index / issue qualification
    // ------------------------------------------------------------------
    always_comb begin
        if (locked_q) begin
            sel_idx     = locked_idx_q;
            issue_valid = req_valid[locked_idx_q];
        end else begin
            sel_idx     = cand_idx;
            issue_valid = cand_valid;
        end
    end

    always_comb begin
        issue_ref        = ref_req && cmd_ready && timing_ok;
        issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

        candidate_valid   = !locked_q && cand_valid;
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
            end else if (candidate_blocked) begin
                locked_q     <= 1'b1;
                locked_idx_q <= cand_idx;
            end
        end
    end

endmodule