`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic                                        clk,
    input  logic                                        rst_n,
    input  logic                                        enq_valid,
    input  logic [50:0]                                 enq_req,
    output logic                                        enq_ready,
    input  logic                                        deq_en,
    input  logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx,
    output logic [DEPTH*51-1:0]                         req_array,
    output logic [DEPTH-1:0]                            req_valid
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
    request_t           entries_q    [DEPTH];
    logic [DEPTH-1:0]   req_valid_q;

    // Next-state (combinational, not stored)
    request_t           entries_d    [DEPTH];
    logic [DEPTH-1:0]   req_valid_d;

    // Helper signals
    request_t               enq_req_unpacked;
    logic                   any_free;
    logic [SEL_WIDTH-1:0]   first_free_idx;
    logic [SEL_WIDTH-1:0]   insert_idx;
    logic                   reuse_slot;
    logic                   do_enq;

    // Unpack packed vector port into request_t before policy logic
    always_comb begin
        enq_req_unpacked = request_t'(enq_req);
    end

    // Lowest-index free slot detection
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = '0;
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (!req_valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // Insertion index, readiness and same-cycle reuse detection
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx;
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
        do_enq     = enq_valid && enq_ready;
    end

    // Explicit next-state ordering: dequeue clear first (suppressed on reuse),
    // then enqueue write wins for the same index.
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            entries_d[j] = entries_q[j];
        end
        req_valid_d = req_valid_q;

        if (deq_en && !reuse_slot) begin
            req_valid_d[sel_idx] = 1'b0;
        end

        if (do_enq) begin
            entries_d[insert_idx]   = enq_req_unpacked;
            req_valid_d[insert_idx] = 1'b1;
        end
    end

    // Sequential state with synchronous active-low reset
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= '0;
            end
            req_valid_q <= '0;
        end else begin
            for (int n = 0; n < DEPTH; n++) begin
                entries_q[n] <= entries_d[n];
            end
            req_valid_q <= req_valid_d;
        end
    end

    // Outputs
    always_comb begin
        req_array = '0;
        for (int m = 0; m < DEPTH; m++) begin
            req_array[m*REQUEST_WIDTH +: REQUEST_WIDTH] = entries_q[m];
        end
        req_valid = req_valid_q;
    end

endmodule