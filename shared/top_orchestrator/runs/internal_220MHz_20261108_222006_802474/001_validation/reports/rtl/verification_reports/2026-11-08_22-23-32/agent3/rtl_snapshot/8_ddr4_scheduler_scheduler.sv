`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter  int DEPTH         = 4,
    localparam int REQUEST_WIDTH = 51,
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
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
    output logic [SEL_WIDTH-1:0] sel_idx,
    output logic                 issue_valid,
    output logic                 issue_ref,
    output logic                 issue_txn
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int NUM_BANKS  = 4;
    localparam int ROW_WIDTH  = 10;
    localparam int BANK_WIDTH = 2;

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
    request_t                 req_q      [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row   [NUM_BANKS];
    logic [DEPTH-1:0]         row_hit;

    logic                     any_row_hit;
    logic                     candidate_found;
    logic [SEL_WIDTH-1:0]     candidate_idx;

    logic [SEL_WIDTH-1:0]     sel_index;
    logic                     candidate_valid;
    logic                     candidate_success;
    logic                     candidate_blocked;
    logic                     successful_issue;

    logic                     locked;
    logic [SEL_WIDTH-1:0]     locked_idx;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_q[i] = req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH];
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
        for (int h = 0; h < DEPTH; h++) begin
            row_hit[h] = req_valid[h]
                         && bank_active[req_q[h].bank]
                         && (open_row[req_q[h].bank] == req_q[h].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        any_row_hit     = 1'b0;
        candidate_found = 1'b0;
        candidate_idx   = {SEL_WIDTH{1'b0}};

        for (int r = 0; r < DEPTH; r++) begin
            if (row_hit[r] && !any_row_hit) begin
                any_row_hit     = 1'b1;
                candidate_found = 1'b1;
                candidate_idx   = SEL_WIDTH'(r);
            end
        end

        if (!any_row_hit) begin
            for (int v = 0; v < DEPTH; v++) begin
                if (req_valid[v] && !candidate_found) begin
                    candidate_found = 1'b1;
                    candidate_idx   = SEL_WIDTH'(v);
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // Selection / issue decode
    // ------------------------------------------------------------------
    always_comb begin
        sel_index         = locked ? locked_idx : candidate_idx;
        issue_valid       = locked ? req_valid[locked_idx] : candidate_found;

        issue_ref         = ref_req && cmd_ready && timing_ok;
        issue_txn         = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
        successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

        candidate_valid   = candidate_found;
        candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
        candidate_blocked = candidate_valid && !ref_req && !candidate_success;

        sel_idx           = sel_index;
    end

    // ------------------------------------------------------------------
    // Selection lock state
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
                end else begin
                    locked     <= locked;
                    locked_idx <= locked_idx;
                end
            end else if (candidate_blocked) begin
                locked     <= 1'b1;
                locked_idx <= candidate_idx;
            end else begin
                locked     <= 1'b0;
                locked_idx <= locked_idx;
            end
        end
    end

endmodule