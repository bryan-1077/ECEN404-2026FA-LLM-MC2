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

    // storage
    request_t                entry_q    [DEPTH];
    logic [DEPTH-1:0]        req_valid_q;

    // next state
    request_t                entry_n    [DEPTH];
    logic [DEPTH-1:0]        req_valid_n;

    // helpers
    request_t                enq_req_s;
    logic                    any_free;
    logic [SEL_WIDTH-1:0]    first_free_idx;
    logic [SEL_WIDTH-1:0]    insert_idx;
    logic [SEL_WIDTH-1:0]    sel_idx_int;
    logic                    reuse_slot;
    logic                    do_enq;

    // unpack packed vector port into request_t before policy logic
    always_comb begin
        enq_req_s = enq_req;
    end

    always_comb begin
        sel_idx_int = SEL_WIDTH'(sel_idx);
    end

    // lowest-index free slot detection
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = {SEL_WIDTH{1'b0}};
        for (int i = DEPTH - 1; i >= 0; i--) begin
            if (!req_valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // insertion index, readiness, same-cycle reuse detection
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx_int;
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx_int);
        do_enq     = enq_valid && enq_ready;
    end

    // explicit next-state ordering: dequeue clear first (suppressed by reuse_slot),
    // then enqueue write wins on the same index
    always_comb begin
        req_valid_n = req_valid_q;
        for (int j = 0; j < DEPTH; j++) begin
            entry_n[j] = entry_q[j];
        end

        if (deq_en && !reuse_slot) begin
            req_valid_n[sel_idx_int] = 1'b0;
        end

        if (do_enq) begin
            entry_n[insert_idx]     = enq_req_s;
            req_valid_n[insert_idx] = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            req_valid_q <= {DEPTH{1'b0}};
            for (int k = 0; k < DEPTH; k++) begin
                entry_q[k] <= '0;
            end
        end else begin
            req_valid_q <= req_valid_n;
            for (int m = 0; m < DEPTH; m++) begin
                entry_q[m] <= entry_n[m];
            end
        end
    end

    // pack stored entries back into packed vector output
    always_comb begin
        req_array = {204{1'b0}};
        for (int n = 0; n < DEPTH; n++) begin
            req_array[n*REQUEST_WIDTH +: REQUEST_WIDTH] = entry_q[n];
        end
    end

    always_comb begin
        req_valid = 4'b0;
        for (int p = 0; p < DEPTH; p++) begin
            req_valid[p] = req_valid_q[p];
        end
    end

endmodule