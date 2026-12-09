`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic [DEPTH*51-1:0]                             req_array,
    input  logic [DEPTH-1:0]                                req_valid,
    input  logic [NUM_BANKS-1:0]                            bank_active,
    input  logic [NUM_BANKS*10-1:0]                         bank_open_row,
    input  logic                                            ref_req,
    input  logic                                            cmd_ready,
    input  logic                                            timing_ok,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0]   sel_idx,
    output logic                                            issue_valid,
    output logic                                            issue_txn,
    output logic                                            issue_ref
);

    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int ROW_WIDTH     = 10;

    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // Unpacked views of packed vector inputs
    request_t                   req_unpacked [DEPTH];
    logic [ROW_WIDTH-1:0]       open_row     [NUM_BANKS];

    // Selection helpers
    logic [DEPTH-1:0]           row_hit;
    logic [SEL_WIDTH-1:0]       new_sel_idx;
    logic                       new_sel_valid;

    // Lock state
    logic                       locked_q;
    logic [SEL_WIDTH-1:0]       locked_idx_q;

    // Candidate / issue helpers
    logic                       candidate_valid;
    logic                       candidate_success;
    logic                       candidate_blocked;
    logic                       successful_issue;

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
            open_row[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        row_hit = {DEPTH{1'b0}};
        for (int h = 0; h < DEPTH; h++) begin
            row_hit[h] = req_valid[h]
                         && bank_active[req_unpacked[h].bank]
                         && (open_row[req_unpacked[h].bank] == req_unpacked[h].row);
        end
    end

    // ------------------------------------------------------------------
    // New (unlocked) selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        logic found;
        found         = 1'b0;
        new_sel_idx   = {SEL_WIDTH{1'b0}};
        new_sel_valid = 1'b0;
        for (int r = 0; r < DEPTH; r++) begin
            if (!found && row_hit[r]) begin
                found         = 1'b1;
                new_sel_idx   = SEL_WIDTH'(r);
                new_sel_valid = 1'b1;
            end
        end
        if (!found) begin
            for (int v = 0; v < DEPTH; v++) begin
                if (!found && req_valid[v]) begin
                    found         = 1'b1;
                    new_sel_idx   = SEL_WIDTH'(v);
                    new_sel_valid = 1'b1;
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // Selected index and validity
    // ------------------------------------------------------------------
    always_comb begin
        if (locked_q) begin
            sel_idx         = locked_idx_q;
            candidate_valid = req_valid[locked_idx_q];
        end else begin
            sel_idx         = new_sel_idx;
            candidate_valid = new_sel_valid;
        end
    end

    // ------------------------------------------------------------------
    // Issue decode (refresh has priority)
    // ------------------------------------------------------------------
    always_comb begin
        issue_valid       = candidate_valid;
        issue_ref         = ref_req && cmd_ready && timing_ok;
        issue_txn         = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
    end

    // ------------------------------------------------------------------
    // Lock state update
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
                locked_idx_q <= new_sel_idx;
            end else begin
                locked_q     <= 1'b0;
                locked_idx_q <= locked_idx_q;
            end
        end
    end

endmodule