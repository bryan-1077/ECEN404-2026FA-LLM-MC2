`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic                     clk,
    input  logic                     rst_n,
    input  logic                     enq_valid,
    input  logic [50:0]              enq_req,
    output logic                     enq_ready,
    input  logic                     deq_en,
    input  logic [1:0]               sel_idx,
    output logic [(DEPTH*51)-1:0]    req_array,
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

    // unpacked view of the enqueue port
    request_t enq_req_s;

    // storage
    request_t                entries_q    [DEPTH];
    request_t                entries_next [DEPTH];
    logic     [DEPTH-1:0]    valid_q;
    logic     [DEPTH-1:0]    valid_next;

    // helper signals
    logic [SEL_WIDTH-1:0] sel_idx_i;
    logic [SEL_WIDTH-1:0] first_free_idx;
    logic [SEL_WIDTH-1:0] insert_idx;
    logic                 any_free;
    logic                 do_enq;
    logic                 reuse_slot;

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

    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx_i;
        enq_ready  = any_free || deq_en;
        do_enq     = enq_valid && enq_ready;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx_i);
    end

    // explicit next-state computation
    always_comb begin
        valid_next = valid_q;
        for (int i = 0; i < DEPTH; i++) begin
            entries_next[i] = entries_q[i];
        end

        if (deq_en && !reuse_slot) begin
            valid_next[sel_idx_i] = 1'b0;
        end

        if (do_enq) begin
            valid_next[insert_idx]   = 1'b1;
            entries_next[insert_idx] = enq_req_s;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int i = 0; i < DEPTH; i++) begin
                entries_q[i] <= '0;
            end
        end else begin
            valid_q <= valid_next;
            for (int i = 0; i < DEPTH; i++) begin
                entries_q[i] <= entries_next[i];
            end
        end
    end

    // outputs
    always_comb begin
        req_array = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH] = REQUEST_WIDTH'(entries_q[i]);
        end
    end

    assign req_valid = valid_q;

endmodule