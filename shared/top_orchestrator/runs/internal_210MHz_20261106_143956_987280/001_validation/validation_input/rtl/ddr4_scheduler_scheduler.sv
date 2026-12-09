`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_scheduler_scheduler (
  input  logic         clk,
  input  logic         rst_n,
  input  logic [203:0] req_array,
  input  logic [3:0]   req_valid,
  input  logic [3:0]   bank_active,
  input  logic [39:0]  bank_open_row,
  input  logic         ref_req,
  input  logic         cmd_ready,
  input  logic         timing_ok,
  output logic [1:0]   sel_idx,
  output logic         issue_valid,
  output logic         issue_txn,
  output logic         issue_ref
);

  // ---------------------------------------------------------------------
  // Local parameters
  // ---------------------------------------------------------------------
  localparam int DEPTH         = 4;
  localparam int NUM_BANKS     = 4;
  localparam int BANK_WIDTH    = 2;
  localparam int ROW_WIDTH      = 10;
  localparam int COL_WIDTH      = 6;
  localparam int DATA_WIDTH     = 32;
  localparam int REQUEST_WIDTH  = 51;
  localparam int SEL_WIDTH      = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

  // ---------------------------------------------------------------------
  // Request payload type (packed, 51 bits)
  // ---------------------------------------------------------------------
  typedef struct packed {
    logic [BANK_WIDTH-1:0] bank;
    logic [ROW_WIDTH-1:0]  row;
    logic [COL_WIDTH-1:0]  col;
    logic                  is_write;
    logic [DATA_WIDTH-1:0] wdata;
  } request_t;

  // ---------------------------------------------------------------------
  // Internal signals
  // ---------------------------------------------------------------------
  request_t                 req_q      [DEPTH];
  logic [ROW_WIDTH-1:0]     open_row   [NUM_BANKS];
  logic [DEPTH-1:0]         row_hit;

  logic                     rh_found;
  logic [SEL_WIDTH-1:0]     rh_idx;
  logic                     fv_found;
  logic [SEL_WIDTH-1:0]     fv_idx;
  logic [SEL_WIDTH-1:0]     cand_idx;

  logic                     locked_q;
  logic [SEL_WIDTH-1:0]     locked_idx_q;

  logic                     candidate_valid;
  logic                     candidate_success;
  logic                     candidate_blocked;
  logic                     successful_issue;

  // ---------------------------------------------------------------------
  // Unpack packed vector ports
  // ---------------------------------------------------------------------
  always_comb begin
    for (int i = 0; i < DEPTH; i++) begin
      req_q[i] = request_t'(req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH]);
    end
  end

  always_comb begin
    for (int b = 0; b < NUM_BANKS; b++) begin
      open_row[b] = bank_open_row[b*ROW_WIDTH +: ROW_WIDTH];
    end
  end

  // ---------------------------------------------------------------------
  // Row-hit computation
  // ---------------------------------------------------------------------
  always_comb begin
    row_hit = {DEPTH{1'b0}};
    for (int h = 0; h < DEPTH; h++) begin
      row_hit[h] = req_valid[h]
                   && bank_active[req_q[h].bank]
                   && (open_row[req_q[h].bank] == req_q[h].row);
    end
  end

  // ---------------------------------------------------------------------
  // Candidate selection: lowest-index row hit, else lowest-index valid
  // ---------------------------------------------------------------------
  always_comb begin
    rh_found = 1'b0;
    rh_idx   = {SEL_WIDTH{1'b0}};
    for (int r = 0; r < DEPTH; r++) begin
      if (!rh_found && row_hit[r]) begin
        rh_found = 1'b1;
        rh_idx   = SEL_WIDTH'(r);
      end
    end
  end

  always_comb begin
    fv_found = 1'b0;
    fv_idx   = {SEL_WIDTH{1'b0}};
    for (int v = 0; v < DEPTH; v++) begin
      if (!fv_found && req_valid[v]) begin
        fv_found = 1'b1;
        fv_idx   = SEL_WIDTH'(v);
      end
    end
  end

  always_comb begin
    cand_idx = rh_found ? rh_idx : fv_idx;
  end

  // ---------------------------------------------------------------------
  // Selected index (locked selection holds stable while blocked)
  // ---------------------------------------------------------------------
  always_comb begin
    sel_idx = locked_q ? locked_idx_q : cand_idx;
  end

  always_comb begin
    issue_valid = req_valid[sel_idx];
  end

  // ---------------------------------------------------------------------
  // Issue / arbitration (refresh has priority)
  // ---------------------------------------------------------------------
  always_comb begin
    issue_ref        = ref_req && cmd_ready && timing_ok;
    issue_txn        = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
    successful_issue = issue_valid && cmd_ready && timing_ok && !ref_req && !issue_ref;
  end

  // ---------------------------------------------------------------------
  // Lock acquisition / release conditions
  // ---------------------------------------------------------------------
  always_comb begin
    candidate_valid   = !locked_q && req_valid[cand_idx];
    candidate_success = candidate_valid && cmd_ready && timing_ok && !ref_req;
    candidate_blocked = candidate_valid && !ref_req && !candidate_success;
  end

  // ---------------------------------------------------------------------
  // Lock state
  // ---------------------------------------------------------------------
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
          locked_q     <= 1'b1;
          locked_idx_q <= locked_idx_q;
        end
      end else begin
        if (candidate_blocked) begin
          locked_q     <= 1'b1;
          locked_idx_q <= cand_idx;
        end else begin
          locked_q     <= 1'b0;
          locked_idx_q <= {SEL_WIDTH{1'b0}};
        end
      end
    end
  end

endmodule