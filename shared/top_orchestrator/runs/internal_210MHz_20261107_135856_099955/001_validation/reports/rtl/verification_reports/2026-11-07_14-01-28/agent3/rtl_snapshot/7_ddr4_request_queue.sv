`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic          clk,
    input  logic          rst_n,
    input  logic          enq_valid,
    input  logic [50:0]   enq_req,
    output logic          enq_ready,
    input  logic          deq_en,
    input  logic [1:0]    sel_idx,
    output logic [203:0]  req_array,
    output logic [3:0]    req_valid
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

    // unpacked storage and validity state
    request_t                entries_q    [DEPTH];
    request_t                entries_next [DEPTH];
    logic [DEPTH-1:0]        valid_q;
    logic [DEPTH-1:0]        valid_next;

    // unpacked view of the packed enqueue port
    request_t                enq_req_s;

    // index / control helpers
    logic [SEL_WIDTH-1:0]    sel_idx_i;
    logic [SEL_WIDTH-1:0]    first_free_idx;
    logic [SEL_WIDTH-1:0]    insert_idx;
    logic                    any_free;
    logic                    enq_fire;
    logic                    reuse_slot;

    // packed output assembly
    logic [DEPTH*REQUEST_WIDTH-1:0] req_array_packed;

    // widths match (51 bits): direct assignment, no struct cast
    assign enq_req_s = enq_req;

    assign sel_idx_i = SEL_WIDTH'(sel_idx);

    // lowest-index free slot
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = {SEL_WIDTH{1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            if (!any_free && !valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // insertion target: lowest free slot, else sel_idx when full and dequeuing
    assign insert_idx = any_free ? first_free_idx : sel_idx_i;

    // ready when a slot is free, or when deq_en frees sel_idx this cycle
    assign enq_ready  = any_free || deq_en;

    assign enq_fire   = enq_valid && enq_ready;

    // explicit same-cycle reuse detection
    assign reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx_i);

    // explicit next-state computation (no reliance on assignment ordering)
    always_comb begin
        valid_next = valid_q;
        for (int j = 0; j < DEPTH; j++) begin
            entries_next[j] = entries_q[j];
        end

        if (deq_en && !reuse_slot) begin
            valid_next[sel_idx_i] = 1'b0;
        end

        if (enq_fire) begin
            entries_next[insert_idx] = enq_req_s;
            valid_next[insert_idx]   = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= '0;
            end
        end else begin
            valid_q <= valid_next;
            for (int n = 0; n < DEPTH; n++) begin
                entries_q[n] <= entries_next[n];
            end
        end
    end

    // pack stored entries into the packed output vector
    always_comb begin
        req_array_packed = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            req_array_packed[m*REQUEST_WIDTH +: REQUEST_WIDTH] = entries_q[m];
        end
    end

    assign req_array = 204'(req_array_packed);
    assign req_valid = 4'(valid_q);

endmodule