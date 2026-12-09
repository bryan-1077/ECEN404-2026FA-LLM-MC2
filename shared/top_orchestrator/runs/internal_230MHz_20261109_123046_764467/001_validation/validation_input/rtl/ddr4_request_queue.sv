`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH      = 4,
    parameter int SEL_WIDTH_P = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
) (
    input  logic                     clk,
    input  logic                     rst_n,
    input  logic                     enq_valid,
    input  logic [50:0]              enq_req,
    output logic                     enq_ready,
    input  logic                     deq_en,
    input  logic [SEL_WIDTH_P-1:0]   sel_idx,
    output logic [DEPTH*51-1:0]      req_array,
    output logic [DEPTH-1:0]         req_valid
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

    // Unpacked view of the incoming packed request vector
    request_t                  enq_req_s;

    // Storage
    request_t                  entries   [DEPTH];
    request_t                  entries_n [DEPTH];
    logic [DEPTH-1:0]          valid_q;
    logic [DEPTH-1:0]          valid_n;

    // Control
    logic [SEL_WIDTH-1:0]      first_free_idx;
    logic [SEL_WIDTH-1:0]      insert_idx;
    logic [SEL_WIDTH-1:0]      sel_idx_i;
    logic                      any_free;
    logic                      reuse_slot;
    logic                      enq_fire;

    // Packed vector port unpacked into request_t (widths match: 51 bits)
    always_comb begin
        enq_req_s = enq_req;
        sel_idx_i = sel_idx[SEL_WIDTH-1:0];
    end

    // Lowest-index free slot detection
    always_comb begin
        first_free_idx = '0;
        any_free       = 1'b0;
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (!valid_q[i]) begin
                first_free_idx = SEL_WIDTH'(i);
                any_free       = 1'b1;
            end
        end
    end

    // Insertion index, readiness, same-cycle slot reuse
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx_i;
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx_i);
        enq_fire   = enq_valid && enq_ready;
    end

    // Explicit next-state computation: dequeue clear first, enqueue write wins
    always_comb begin
        valid_n = valid_q;
        for (int i = 0; i < DEPTH; i++) begin
            entries_n[i] = entries[i];
        end

        if (deq_en && !reuse_slot) begin
            valid_n[sel_idx_i] = 1'b0;
        end

        if (enq_fire) begin
            entries_n[insert_idx] = enq_req_s;
            valid_n[insert_idx]   = 1'b1;
        end
    end

    // Sequential state with synchronous active-low reset
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int i = 0; i < DEPTH; i++) begin
                entries[i] <= '0;
            end
        end else begin
            valid_q <= valid_n;
            for (int i = 0; i < DEPTH; i++) begin
                entries[i] <= entries_n[i];
            end
        end
    end

    // Outputs
    always_comb begin
        req_valid = valid_q;
        for (int i = 0; i < DEPTH; i++) begin
            req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH] = entries[i];
        end
    end

endmodule