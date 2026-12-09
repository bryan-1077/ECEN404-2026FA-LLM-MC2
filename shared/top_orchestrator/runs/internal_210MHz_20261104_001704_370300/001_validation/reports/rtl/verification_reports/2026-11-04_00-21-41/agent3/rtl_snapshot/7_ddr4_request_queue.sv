`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic                                            enq_valid,
    input  logic [50:0]                                     enq_req,
    output logic                                            enq_ready,
    input  logic                                            deq_en,
    input  logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0]   sel_idx,
    output logic [(DEPTH*51)-1:0]                           req_array,
    output logic [DEPTH-1:0]                                req_valid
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

    // Unpacked view of the packed input request payload
    request_t                 enq_req_s;

    // Storage
    request_t                 entries_q    [DEPTH];
    logic     [DEPTH-1:0]     valid_q;

    // Next-state
    request_t                 entries_next [DEPTH];
    logic     [DEPTH-1:0]     valid_next;

    // Control
    logic                     any_free;
    logic [SEL_WIDTH-1:0]     first_free_idx;
    logic [SEL_WIDTH-1:0]     insert_idx;
    logic                     do_enq;
    logic                     reuse_slot;

    // Unpack packed vector port into request_t (widths match)
    always_comb begin
        enq_req_s = request_t'(enq_req);
    end

    // Lowest-index free slot detection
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

    // Insertion index, readiness, same-cycle reuse detection
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx;
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
        do_enq     = enq_valid && enq_ready;
    end

    // Explicit next-state computation: dequeue clear is suppressed by reuse_slot,
    // then enqueue applies its data and validity write.
    always_comb begin
        valid_next = valid_q;
        for (int j = 0; j < DEPTH; j++) begin
            entries_next[j] = entries_q[j];
        end

        if (deq_en && !reuse_slot) begin
            valid_next[sel_idx] = 1'b0;
        end

        if (do_enq) begin
            entries_next[insert_idx] = enq_req_s;
            valid_next[insert_idx]   = 1'b1;
        end
    end

    // Sequential state update with synchronous active-low reset
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= '0;
            end
        end else begin
            valid_q <= valid_next;
            for (int m = 0; m < DEPTH; m++) begin
                entries_q[m] <= entries_next[m];
            end
        end
    end

    // Outputs
    always_comb begin
        req_valid = valid_q;
        req_array = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int n = 0; n < DEPTH; n++) begin
            req_array[(n*REQUEST_WIDTH) +: REQUEST_WIDTH] = REQUEST_WIDTH'(entries_q[n]);
        end
    end

endmodule