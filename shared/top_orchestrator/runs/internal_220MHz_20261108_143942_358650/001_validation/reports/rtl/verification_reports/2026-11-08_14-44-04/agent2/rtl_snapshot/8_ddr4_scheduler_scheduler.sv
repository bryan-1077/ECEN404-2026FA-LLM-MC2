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
  output logic         issue_ref,
  output logic         issue_txn,
  output logic         issue_valid,
  output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx
);

  // ------------------------------------------------------------------
  // Local parameters
  // ------------------------------------------------------------------
  localparam int REQUEST_WIDTH = 51;
  localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
  localparam int ROW_WIDTH     = 10;
  localparam int BANK_WIDTH    = 2;
  localparam int COL_WIDTH     = 6;
  localparam int DATA_WIDTH    = 32;

  // ------------------------------------------------------------------
  // Request payload type (51 bits)
  // ------------------------------------------------------------------
  typedef struct packed {
    logic [BANK_WIDTH-1:0] bank;
    logic [ROW_WIDTH-1:0]  row;
    logic [COL_WIDTH-1:0]  col;
    logic                  is_write;
    logic [DATA_WIDTH-1:0] wdata;
  } request_t;

  // ------------------------------------------------------------------
  // Internal signals
  // ------------------------------------------------------------------
  request_t                 req_q      [DEPTH];
  logic [ROW_WIDTH-1:0]     open_row   [NUM_BANKS];
  logic [DEPTH-1:0]         row_hit;

  logic                     any_row_hit;
  logic [SEL_WIDTH-1:0]     row_hit_idx;
  logic                     any_valid;
  logic [SEL_WIDTH-1:0]     first_valid_idx;

  logic [SEL_WIDTH-1:0]     candidate_idx;
  logic                     candidate_valid;
  logic                     candidate_success;
  logic                     candidate_blocked;

  logic                     locked_q;
  logic [SEL_WIDTH-1:0]     locked_idx_q;

  logic [SEL_WIDTH-1:0]     sel_idx_c;
  logic                     issue_valid_c;
  logic                     issue_ref_c;
  logic                     issue_txn_c;
  logic                     successful_issue;

  // ------------------------------------------------------------------
  // Unpack packed vector ports
  // ------------------------------------------------------------------
  always_comb begin
    for (int u = 0; u < DEPTH; u++) begin
      req_q[u] = req_array[u*REQUEST_WIDTH +: REQUEST_WIDTH];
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
    for (int j = 0; j < DEPTH; j++) begin
      row_hit[j] = req_valid[j]
                   && bank_active[req_q[j].bank]
                   && (open_row[req_q[j].bank] == req_q[j].row);
    end
  end

  // ------------------------------------------------------------------
  // Lowest-index row-hit selection (ascending scan)
  // ------------------------------------------------------------------
  always_comb begin
    any_row_hit = 1'b0;
    row_hit_idx = {SEL_WIDTH{1'b0}};
    for (int k = 0; k < DEPTH; k++) begin
      if (row_hit[k] && !any_row_hit) begin
        any_row_hit = 1'b1;
        row_hit_idx = SEL_WIDTH'(k);
      end
    end
  end

  // ------------------------------------------------------------------
  // Lowest-index valid selection (ascending scan)
  // ------------------------------------------------------------------
  always_comb begin
    any_valid       = 1'b0;
    first_valid_idx = {SEL_WIDTH{1'b0}};
    for (int m = 0; m < DEPTH; m++) begin
      if (req_valid[m] && !any_valid) begin
        any_valid       = 1'b1;
        first_valid_idx = SEL_WIDTH'(m);
      end
    end
  end

  // ------------------------------------------------------------------
  // Candidate selection (row-hit first, else first valid)
  // ------------------------------------------------------------------
  always_comb begin
    candidate_valid = any_valid;
    if (any_row_hit) begin
      candidate_idx = row_hit_idx;
    end else begin
      candidate_idx = first_valid_idx;
    end
  end

  // ------------------------------------------------------------------
  // Selection output / issue decode
  // ------------------------------------------------------------------
  always_comb begin
    if (locked_q) begin
      sel_idx_c     = locked_idx_q;
      issue_valid_c = req_valid[locked_idx_q];
    end else begin
      sel_idx_c     = candidate_idx;
      issue_valid_c = candidate_valid;
    end
  end

  always_comb begin
    issue_ref_c       = ref_req && cmd_ready && timing_ok;
    issue_txn_c       = issue_valid_c && cmd_ready && timing_ok && !ref_req && !issue_ref_c;
    successful_issue  = issue_valid_c && cmd_ready && timing_ok && !ref_req && !issue_ref_c;
    candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
    candidate_blocked = candidate_valid && !ref_req && !candidate_success;
  end

  assign sel_idx     = sel_idx_c;
  assign issue_valid = issue_valid_c;
  assign issue_ref   = issue_ref_c;
  assign issue_txn   = issue_txn_c;

  // ------------------------------------------------------------------
  // Lock state (synchronous active-low reset)
  // ------------------------------------------------------------------
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      locked_q     <= 1'b0;
      locked_idx_q <= {SEL_WIDTH{1'b0}};
    end else begin
      if (locked_q) begin
        if (successful_issue) begin
          locked_q <= 1'b0;
        end
      end else begin
        if (candidate_blocked) begin
          locked_q     <= 1'b1;
          locked_idx_q <= candidate_idx;
        end
      end
    end
  end

endmodule