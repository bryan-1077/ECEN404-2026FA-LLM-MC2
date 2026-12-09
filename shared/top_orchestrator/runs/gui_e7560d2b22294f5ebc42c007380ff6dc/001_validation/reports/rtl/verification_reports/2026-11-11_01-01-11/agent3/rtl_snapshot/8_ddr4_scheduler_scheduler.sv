`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
    parameter int DEPTH     = 4,
    parameter int NUM_BANKS = 4
) (
    input  logic                                          clk,
    input  logic                                          rst_n,
    input  logic [DEPTH*51-1:0]                           req_array,
    input  logic [DEPTH-1:0]                              req_valid,
    input  logic [NUM_BANKS-1:0]                          bank_active,
    input  logic [NUM_BANKS*10-1:0]                       bank_open_row,
    input  logic                                          ref_req,
    input  logic                                          cmd_ready,
    input  logic                                          timing_ok,
    output logic                                          issue_valid,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx,
    output logic                                          issue_ref,
    output logic                                          issue_txn
);

  // ---------------------------------------------------------------------------
  // Local parameters
  // ---------------------------------------------------------------------------
  localparam int REQUEST_WIDTH = 51;
  localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
  localparam int BANK_WIDTH    = 2;
  localparam int ROW_WIDTH     = 10;
  localparam int COL_WIDTH     = 6;
  localparam int DATA_WIDTH    = 32;

  // ---------------------------------------------------------------------------
  // Request payload type (51 bits: bank[2], row[10], col[6], is_write[1], wdata[32])
  // ---------------------------------------------------------------------------
  typedef struct packed {
    logic [BANK_WIDTH-1:0] bank;
    logic [ROW_WIDTH-1:0]  row;
    logic [COL_WIDTH-1:0]  col;
    logic                  is_write;
    logic [DATA_WIDTH-1:0] wdata;
  } request_t;

  // ---------------------------------------------------------------------------
  // Internal signals
  // ---------------------------------------------------------------------------
  request_t             req_q        [DEPTH];
  logic [DEPTH-1:0]     row_hit;

  logic                 row_hit_found;
  logic [SEL_WIDTH-1:0] row_hit_idx;
  logic                 first_valid_found;
  logic [SEL_WIDTH-1:0] first_valid_idx;

  logic                 candidate_valid;
  logic [SEL_WIDTH-1:0] candidate_idx;
  logic                 candidate_success;
  logic                 candidate_blocked;
  logic                 successful_issue;

  logic                 locked_q;
  logic [SEL_WIDTH-1:0] locked_idx_q;

  // ---------------------------------------------------------------------------
  // Unpack packed vector port into request_t entries
  // ---------------------------------------------------------------------------
  always_comb begin
    for (int i = 0; i < DEPTH; i++) begin
      req_q[i] = request_t'(req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH]);
    end
  end

  // ---------------------------------------------------------------------------
  // Row-hit computation
  // ---------------------------------------------------------------------------
  always_comb begin
    for (int j = 0; j < DEPTH; j++) begin
      row_hit[j] = req_valid[j] &&
                   bank_active[req_q[j].bank] &&
                   (bank_open_row[(int'(req_q[j].bank) * ROW_WIDTH) +: ROW_WIDTH] == req_q[j].row);
    end
  end

  // ---------------------------------------------------------------------------
  // Lowest-index row-hit scan (ascending order)
  // ---------------------------------------------------------------------------
  always_comb begin
    row_hit_found = 1'b0;
    row_hit_idx   = {SEL_WIDTH{1'b0}};
    for (int k = 0; k < DEPTH; k++) begin
      if (!row_hit_found && row_hit[k]) begin
        row_hit_found = 1'b1;
        row_hit_idx   = SEL_WIDTH'(k);
      end
    end
  end

  // ---------------------------------------------------------------------------
  // Lowest-index valid scan (ascending order) - fallback
  // ---------------------------------------------------------------------------
  always_comb begin
    first_valid_found = 1'b0;
    first_valid_idx   = {SEL_WIDTH{1'b0}};
    for (int m = 0; m < DEPTH; m++) begin
      if (!first_valid_found && req_valid[m]) begin
        first_valid_found = 1'b1;
        first_valid_idx   = SEL_WIDTH'(m);
      end
    end
  end

  // ---------------------------------------------------------------------------
  // Candidate selection: row-hit first, else first valid
  // ---------------------------------------------------------------------------
  always_comb begin
    if (row_hit_found) begin
      candidate_valid = 1'b1;
      candidate_idx   = row_hit_idx;
    end else begin
      candidate_valid = first_valid_found;
      candidate_idx   = first_valid_idx;
    end
  end

  // ---------------------------------------------------------------------------
  // Outputs and issue decisions
  // ---------------------------------------------------------------------------
  always_comb begin
    if (locked_q) begin
      sel_idx     = locked_idx_q;
      issue_valid = req_valid[locked_idx_q];
    end else begin
      sel_idx     = candidate_idx;
      issue_valid = candidate_valid;
    end

    issue_ref         = ref_req && cmd_ready && timing_ok;
    issue_txn         = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

    candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
    candidate_blocked = candidate_valid && !ref_req && !candidate_success;
  end

  // ---------------------------------------------------------------------------
  // Selection lock state
  // ---------------------------------------------------------------------------
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      locked_q     <= 1'b0;
      locked_idx_q <= {SEL_WIDTH{1'b0}};
    end else begin
      if (locked_q) begin
        if (successful_issue) begin
          locked_q <= 1'b0;
        end
      end else if (candidate_blocked) begin
        locked_q     <= 1'b1;
        locked_idx_q <= candidate_idx;
      end
    end
  end

endmodule