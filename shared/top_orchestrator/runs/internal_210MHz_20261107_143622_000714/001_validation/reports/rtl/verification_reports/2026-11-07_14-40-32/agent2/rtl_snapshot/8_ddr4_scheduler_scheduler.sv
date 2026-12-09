`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH = 4
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic [3:0]                                      bank_active,
    input  logic [39:0]                                     bank_open_row,
    input  logic                                            cmd_ready,
    input  logic                                            ref_req,
    input  logic [203:0]                                    req_array,
    input  logic [3:0]                                      req_valid,
    input  logic                                            timing_ok,
    output logic                                            issue_ref,
    output logic                                            issue_txn,
    output logic                                            issue_valid,
    output logic [(((DEPTH <= 1) ? 1 : $clog2(DEPTH)) - 1):0] sel_idx
);

    // ------------------------------------------------------------------
    // Local parameters
    // ------------------------------------------------------------------
    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int NUM_BANKS     = 4;
    localparam int ROW_WIDTH     = 10;
    localparam int BANK_WIDTH    = 2;

    // ------------------------------------------------------------------
    // Request payload type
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
    request_t                 req_q      [DEPTH];
    logic [ROW_WIDTH-1:0]     open_row   [NUM_BANKS];
    logic [DEPTH-1:0]         row_hit;

    logic [SEL_WIDTH-1:0]     cand_idx;
    logic                     cand_valid;
    logic                     row_hit_found;
    logic                     valid_found;

    logic                     cand_success;
    logic                     cand_blocked;
    logic                     successful_issue;

    logic                     locked;
    logic [SEL_WIDTH-1:0]     locked_idx;
    logic [SEL_WIDTH-1:0]     sel_idx_int;

    // ------------------------------------------------------------------
    // Unpack packed vector ports
    // ------------------------------------------------------------------
    always_comb begin
        for (int i = 0; i < DEPTH; i++) begin
            req_q[i] = req_array[(i * REQUEST_WIDTH) +: REQUEST_WIDTH];
        end
    end

    always_comb begin
        for (int b = 0; b < NUM_BANKS; b++) begin
            open_row[b] = bank_open_row[(b * ROW_WIDTH) +: ROW_WIDTH];
        end
    end

    // ------------------------------------------------------------------
    // Row-hit computation
    // ------------------------------------------------------------------
    always_comb begin
        for (int k = 0; k < DEPTH; k++) begin
            row_hit[k] = req_valid[k]
                         && bank_active[req_q[k].bank]
                         && (open_row[req_q[k].bank] == req_q[k].row);
        end
    end

    // ------------------------------------------------------------------
    // Candidate selection: lowest-index row hit, else lowest-index valid
    // ------------------------------------------------------------------
    always_comb begin
        row_hit_found = 1'b0;
        valid_found   = 1'b0;
        cand_idx      = {SEL_WIDTH{1'b0}};

        for (int m = 0; m < DEPTH; m++) begin
            if (row_hit[m] && !row_hit_found) begin
                row_hit_found = 1'b1;
                cand_idx      = SEL_WIDTH'(m);
            end
        end

        if (!row_hit_found) begin
            for (int n = 0; n < DEPTH; n++) begin
                if (req_valid[n] && !valid_found) begin
                    valid_found = 1'b1;
                    cand_idx    = SEL_WIDTH'(n);
                end
            end
        end

        cand_valid = row_hit_found || valid_found;
    end

    // ------------------------------------------------------------------
    // Selected index / validity (locked selection holds while blocked)
    // ------------------------------------------------------------------
    always_comb begin
        if (locked) begin
            sel_idx_int = locked_idx;
            issue_valid = req_valid[locked_idx];
        end else begin
            sel_idx_int = cand_idx;
            issue_valid = cand_valid;
        end
    end

    assign sel_idx = sel_idx_int;

    // ------------------------------------------------------------------
    // Issue decisions (refresh has priority, mutually exclusive)
    // ------------------------------------------------------------------
    assign issue_ref        = ref_req && cmd_ready && timing_ok;
    assign issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    assign successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

    assign cand_success = cand_valid && cmd_ready && timing_ok && !ref_req;
    assign cand_blocked = cand_valid && !ref_req && !cand_success;

    // ------------------------------------------------------------------
    // Lock state
    // ------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            locked     <= 1'b0;
            locked_idx <= {SEL_WIDTH{1'b0}};
        end else if (locked) begin
            if (successful_issue) begin
                locked     <= 1'b0;
                locked_idx <= {SEL_WIDTH{1'b0}};
            end
        end else if (cand_blocked) begin
            locked     <= 1'b1;
            locked_idx <= cand_idx;
        end
    end

endmodule