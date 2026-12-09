`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
  parameter int DEPTH     = 4,
  parameter int NUM_BANKS = 4,
  parameter int ROW_WIDTH = 10
) (
  input  logic                             clk,
  input  logic                             rst_n,
  input  logic [NUM_BANKS-1:0]             bank_active,
  input  logic [NUM_BANKS*ROW_WIDTH-1:0]   bank_open_row,
  input  logic                             cmd_ready,
  input  logic                             timing_ok,
  input  logic                             ref_req,
  input  logic [DEPTH*51-1:0]              req_array,
  input  logic [DEPTH-1:0]                 req_valid,
  output logic                             issue_ref,
  output logic                             issue_txn,
  output logic                             issue_valid,
  output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx
);

  // ------------------------------------------------------------------
  // Local parameters
  // ------------------------------------------------------------------
  localparam int REQUEST_WIDTH = 51;
  localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
  localparam int BANK_WIDTH    = 2;
  localparam int COL_WIDTH     = 6;
  localparam int DATA_WIDTH    = 32;

  // ------------------------------------------------------------------
  // Request payload type (packed, 51 bits)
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
  logic [ROW_WIDTH-1:0]     open_row_q [NUM_BANKS];

  logic [DEPTH-1:0]         row_hit;

  logic                     rowhit_found;
  logic [SEL_WIDTH-1:0]     rowhit_idx;
  logic                     valid_found;
  logic [SEL_WIDTH-1:0]     valid_idx;

  logic                     comb_sel_valid;
  logic [SEL_WIDTH-1:0]     comb_sel_idx;

  logic                     locked_q;
  logic [SEL_WIDTH-1:0]     locked_idx_q;

  logic                     candidate_valid;
  logic [SEL_WIDTH-1:0]     candidate_idx;
  logic                     candidate_success;
  logic                     candidate_blocked;
  logic                     successful_issue;

  // ------------------------------------------------------------------
  // Unpack packed vector ports
  // ------------------------------------------------------------------
  always_comb begin
    for (int u = 0; u < DEPTH; u++) begin
      req_q[u] = request_t'(req_array[u*REQUEST_WIDTH +: REQUEST_WIDTH]);
    end
  end

  always_comb begin
    for (int b = 0; b < NUM_BANKS; b++) begin
      open_row_q[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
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
                   && (open_row_q[req_q[h].bank] == req_q[h].row);
    end
  end

  // ------------------------------------------------------------------
  // Lowest-index row-hit selection (ascending scan)
  // ------------------------------------------------------------------
  always_comb begin
    rowhit_found = 1'b0;
    rowhit_idx   = {SEL_WIDTH{1'b0}};
    for (int r = 0; r < DEPTH; r++) begin
      if (!rowhit_found && row_hit[r]) begin
        rowhit_found = 1'b1;
        rowhit_idx   = SEL_WIDTH'(r);
      end
    end
  end

  // ------------------------------------------------------------------
  // Lowest-index valid selection (ascending scan, fallback)
  // ------------------------------------------------------------------
  always_comb begin
    valid_found = 1'b0;
    valid_idx   = {SEL_WIDTH{1'b0}};
    for (int v = 0; v < DEPTH; v++) begin
      if (!valid_found && req_valid[v]) begin
        valid_found = 1'b1;
        valid_idx   = SEL_WIDTH'(v);
      end
    end
  end

  always_comb begin
    if (rowhit_found) begin
      comb_sel_valid = 1'b1;
      comb_sel_idx   = rowhit_idx;
    end else begin
      comb_sel_valid = valid_found;
      comb_sel_idx   = valid_idx;
    end
  end

  // ------------------------------------------------------------------
  // Candidate (locked selection has absolute precedence)
  // ------------------------------------------------------------------
  always_comb begin
    if (locked_q) begin
      candidate_idx   = locked_idx_q;
      candidate_valid = req_valid[locked_idx_q];
    end else begin
      candidate_idx   = comb_sel_idx;
      candidate_valid = comb_sel_valid;
    end
  end

  // ------------------------------------------------------------------
  // Outputs
  // ------------------------------------------------------------------
  assign sel_idx     = candidate_idx;
  assign issue_valid = candidate_valid;

  assign issue_ref   = ref_req && cmd_ready && timing_ok;
  assign issue_txn   = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

  assign candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
  assign candidate_blocked = candidate_valid && !ref_req && !candidate_success;
  assign successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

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
          locked_q     <= 1'b0;
          locked_idx_q <= {SEL_WIDTH{1'b0}};
        end else begin
          locked_q     <= locked_q;
          locked_idx_q <= locked_idx_q;
        end
      end else begin
        if (candidate_blocked) begin
          locked_q     <= 1'b1;
          locked_idx_q <= candidate_idx;
        end else begin
          locked_q     <= 1'b0;
          locked_idx_q <= {SEL_WIDTH{1'b0}};
        end
      end
    end
  end

endmodule