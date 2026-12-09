`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler #(
  parameter int DEPTH     = 4,
  parameter int NUM_BANKS = 4
) (
  input  logic                                         clk,
  input  logic                                         rst_n,
  input  logic [NUM_BANKS-1:0]                         bank_active,
  input  logic [NUM_BANKS*10-1:0]                      bank_open_row,
  input  logic                                         cmd_ready,
  input  logic                                         ref_req,
  input  logic [DEPTH*51-1:0]                          req_array,
  input  logic [DEPTH-1:0]                             req_valid,
  input  logic                                         timing_ok,
  output logic                                         issue_ref,
  output logic                                         issue_txn,
  output logic                                         issue_valid,
  output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx
);

  // ------------------------------------------------------------------
  // Local parameters
  // ------------------------------------------------------------------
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
  request_t                 req_q [DEPTH];
  logic [DEPTH-1:0]         row_hit;

  logic                     candidate_valid;
  logic [SEL_WIDTH-1:0]     candidate_idx;
  logic                     candidate_success;
  logic                     candidate_blocked;

  logic                     lock_valid;
  logic [SEL_WIDTH-1:0]     lock_idx;

  logic                     successful_issue;

  // ------------------------------------------------------------------
  // Unpack packed request vector into request_t entries
  // ------------------------------------------------------------------
  always_comb begin : unpack_proc
    for (int i = 0; i < DEPTH; i++) begin
      req_q[i] = request_t'(req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH]);
    end
  end

  // ------------------------------------------------------------------
  // Row-hit computation
  // row_hit[i] = req_valid[i] && bank_active[bank] && (bank_open_row[bank] == row)
  // ------------------------------------------------------------------
  always_comb begin : row_hit_proc
    logic [1:0] bank_sel;
    int         bank_base;
    row_hit = {DEPTH{1'b0}};
    for (int j = 0; j < DEPTH; j++) begin
      bank_sel   = req_q[j].bank;
      bank_base  = int'(bank_sel) * ROW_WIDTH;
      row_hit[j] = req_valid[j] && bank_active[bank_sel] &&
                   (bank_open_row[bank_base +: ROW_WIDTH] == req_q[j].row);
    end
  end

  // ------------------------------------------------------------------
  // Candidate selection: lowest-index row hit, else lowest-index valid
  // ------------------------------------------------------------------
  always_comb begin : sel_proc
    logic                 rh_found;
    logic                 v_found;
    logic [SEL_WIDTH-1:0] rh_idx;
    logic [SEL_WIDTH-1:0] v_idx;

    rh_found = 1'b0;
    v_found  = 1'b0;
    rh_idx   = {SEL_WIDTH{1'b0}};
    v_idx    = {SEL_WIDTH{1'b0}};

    for (int k = 0; k < DEPTH; k++) begin
      if (row_hit[k] && !rh_found) begin
        rh_found = 1'b1;
        rh_idx   = SEL_WIDTH'(k);
      end
      if (req_valid[k] && !v_found) begin
        v_found = 1'b1;
        v_idx   = SEL_WIDTH'(k);
      end
    end

    candidate_valid = rh_found | v_found;
    candidate_idx   = rh_found ? rh_idx : v_idx;
  end

  // ------------------------------------------------------------------
  // Output / issue decode
  // ------------------------------------------------------------------
  always_comb begin : issue_proc
    sel_idx     = lock_valid ? lock_idx : candidate_idx;
    issue_valid = lock_valid ? req_valid[lock_idx] : candidate_valid;

    issue_ref   = ref_req && cmd_ready && timing_ok;
    issue_txn   = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
  end

  always_comb begin : candidate_state_proc
    successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
    candidate_blocked = candidate_valid && !ref_req && !candidate_success;
  end

  // ------------------------------------------------------------------
  // Lock state: acquire on blocked candidate, clear only on successful issue
  // ------------------------------------------------------------------
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      lock_valid <= 1'b0;
      lock_idx   <= {SEL_WIDTH{1'b0}};
    end else begin
      if (lock_valid) begin
        if (successful_issue) begin
          lock_valid <= 1'b0;
          lock_idx   <= {SEL_WIDTH{1'b0}};
        end else begin
          lock_valid <= 1'b1;
          lock_idx   <= lock_idx;
        end
      end else begin
        if (candidate_blocked) begin
          lock_valid <= 1'b1;
          lock_idx   <= candidate_idx;
        end else begin
          lock_valid <= 1'b0;
          lock_idx   <= {SEL_WIDTH{1'b0}};
        end
      end
    end
  end

endmodule