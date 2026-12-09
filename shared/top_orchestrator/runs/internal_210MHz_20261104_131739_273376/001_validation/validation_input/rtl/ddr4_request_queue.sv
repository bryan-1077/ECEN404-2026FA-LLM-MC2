`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         enq_valid,
    input  logic [50:0]  enq_req,
    output logic         enq_ready,
    input  logic         deq_en,
    input  logic [1:0]   sel_idx,
    output logic [203:0] req_array,
    output logic [3:0]   req_valid
);

    localparam int REQUEST_WIDTH = 51;
    localparam int SEL_WIDTH     = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // Stored state
    request_t              entry_q   [DEPTH];
    logic [DEPTH-1:0]      valid_q;

    // Unpacked input request
    request_t              enq_req_s;

    // Combinational helpers
    logic                  any_free;
    logic [SEL_WIDTH-1:0]  first_free_idx;
    logic [SEL_WIDTH-1:0]  sel_idx_int;
    logic [SEL_WIDTH-1:0]  insert_idx;
    logic                  reuse_slot;
    logic                  do_enqueue;

    // Widths match (51 bits): direct assignment, no struct casting
    always_comb begin
        enq_req_s = enq_req;
    end

    always_comb begin
        sel_idx_int = sel_idx[SEL_WIDTH-1:0];
    end

    // Lowest-index free slot
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = {SEL_WIDTH{1'b0}};
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (!valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    always_comb begin
        enq_ready  = any_free || deq_en;
        insert_idx = any_free ? first_free_idx : sel_idx_int;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx_int);
        do_enqueue = enq_valid && enq_ready;
    end

    // Outputs
    always_comb begin
        req_array = {204{1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH] = entry_q[i];
        end
    end

    always_comb begin
        req_valid = 4'b0;
        for (int i = 0; i < DEPTH; i++) begin
            req_valid[i] = valid_q[i];
        end
    end

    // Sequential state with explicit next-state ordering
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int i = 0; i < DEPTH; i++) begin
                entry_q[i] <= '0;
            end
        end else begin
            if (deq_en && !reuse_slot) begin
                valid_q[sel_idx_int] <= 1'b0;
            end
            if (do_enqueue) begin
                entry_q[insert_idx] <= enq_req_s;
                valid_q[insert_idx] <= 1'b1;
            end
        end
    end

endmodule