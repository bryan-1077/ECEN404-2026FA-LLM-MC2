`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int SEL_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
) (
    input  logic                 clk,
    input  logic                 rst_n,
    input  logic [3:0]           bank_active,
    input  logic [39:0]          bank_open_row,
    input  logic                 cmd_ready,
    input  logic                 ref_req,
    input  logic [203:0]         req_array,
    input  logic [3:0]           req_valid,
    input  logic                 timing_ok,
    output logic                 issue_ref,
    output logic                 issue_txn,
    output logic                 issue_valid,
    output logic [SEL_WIDTH-1:0] sel_idx
);

    localparam int REQUEST_WIDTH = 51;
    localparam int NUM_BANKS     = 4;
    localparam int ROW_WIDTH     = 10;

    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // Unpacked view of the packed request queue vector
    request_t req_q [DEPTH];

    for (genvar gi = 0; gi < DEPTH; gi++) begin : g_unpack_req
        assign req_q[gi] = req_array[gi*REQUEST_WIDTH +: REQUEST_WIDTH];
    end

    // Unpacked view of the open-row vector
    logic [ROW_WIDTH-1:0] bank_row [NUM_BANKS];

    for (genvar gb = 0; gb < NUM_BANKS; gb++) begin : g_unpack_row
        assign bank_row[gb] = bank_open_row[gb*ROW_WIDTH +: ROW_WIDTH];
    end

    // Row-hit computation
    logic [DEPTH-1:0] row_hit;

    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            row_hit[i] = req_valid[i]
                         && bank_active[req_q[i].bank]
                         && (bank_row[req_q[i].bank] == req_q[i].row);
        end
    end

    // Candidate selection: lowest-index row hit, else lowest-index valid
    logic                 cand_found;
    logic [SEL_WIDTH-1:0] cand_idx;

    always_comb begin
        cand_found = 1'b0;
        cand_idx   = {SEL_WIDTH{1'b0}};
        for (int h = 0; h < DEPTH; h++) begin
            if (!cand_found && row_hit[h]) begin
                cand_found = 1'b1;
                cand_idx   = SEL_WIDTH'(h);
            end
        end
        if (!cand_found) begin
            for (int v = 0; v < DEPTH; v++) begin
                if (!cand_found && req_valid[v]) begin
                    cand_found = 1'b1;
                    cand_idx   = SEL_WIDTH'(v);
                end
            end
        end
    end

    // Lock state
    logic                 locked_q;
    logic [SEL_WIDTH-1:0] locked_idx_q;

    logic candidate_valid;
    logic candidate_success;
    logic candidate_blocked;
    logic successful_issue;

    always_comb begin
        if (locked_q) begin
            sel_idx         = locked_idx_q;
            candidate_valid = req_valid[locked_idx_q];
        end else begin
            sel_idx         = cand_idx;
            candidate_valid = cand_found;
        end
    end

    always_comb begin
        issue_valid       = candidate_valid;
        issue_ref         = ref_req && cmd_ready && timing_ok;
        issue_txn         = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    end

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