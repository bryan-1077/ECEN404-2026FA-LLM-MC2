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
  output logic         issue_ref,
  output logic         issue_txn,
  output logic         issue_valid,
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

  logic                     row_hit_found;
  logic [SEL_WIDTH-1:0]     row_hit_idx;
  logic                     valid_found;
  logic [SEL_WIDTH-1:0]     valid_idx;

  logic                     candidate_valid;
  logic [SEL_WIDTH-1:0]     candidate_idx;
  logic                     candidate_success;
  logic                     candidate_blocked;
  logic                     successful_issue;

  logic                     locked_q;
  logic [SEL_WIDTH-1:0]     locked_idx_q;

  // ------------------------------------------------------------------
  // Unpack packed vector ports
  // ------------------------------------------------------------------
  always_comb begin
    for (int i = 0; i < DEPTH; i++) begin
      req_unpacked[i] = req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH];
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
    row_hit = '0;
    for (int j = 0; j < DEPTH; j++) begin
      row_hit[j] = req_valid[j]
                   && bank_active[req_unpacked[j].bank]
                   && (open_row[req_unpacked[j].bank] == req_unpacked[j].row);
    end
  end

  // ------------------------------------------------------------------
  // Candidate selection: lowest-index row hit, else lowest-index valid
  // Scanned in ascending index order.
  // ------------------------------------------------------------------
  always_comb begin
    row_hit_found = 1'b0;
    row_hit_idx   = '0;
    valid_found   = 1'b0;
    valid_idx     = '0;
    for (int k = 0; k < DEPTH; k++) begin
      if (row_hit[k] && !row_hit_found) begin
        row_hit_found = 1'b1;
        row_hit_idx   = SEL_WIDTH'(k);
      end
      if (req_valid[k] && !valid_found) begin
        valid_found = 1'b1;
        valid_idx   = SEL_WIDTH'(k);
      end
    end

    candidate_valid = row_hit_found || valid_found;
    candidate_idx   = row_hit_found ? row_hit_idx : valid_idx;
  end

  // ------------------------------------------------------------------
  // Outputs and issue decisions
  // ------------------------------------------------------------------
  always_comb begin
    sel_idx     = locked_q ? locked_idx_q : candidate_idx;
    issue_valid = locked_q ? req_valid[locked_idx_q] : candidate_valid;

    issue_ref   = ref_req && cmd_ready && timing_ok;
    issue_txn   = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

    successful_issue  = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;

    candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
    candidate_blocked = candidate_valid && !ref_req && !candidate_success;
  end

  // ------------------------------------------------------------------
  // Selection lock state
  // ------------------------------------------------------------------
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      locked_q     <= 1'b0;
      locked_idx_q <= '0;
    end else begin
      if (locked_q) begin
        if (successful_issue) begin
          locked_q     <= 1'b0;
          locked_idx_q <= '0;
        end
      end else if (candidate_blocked) begin
        locked_q     <= 1'b1;
        locked_idx_q <= candidate_idx;
      end
    end
  end

endmodule