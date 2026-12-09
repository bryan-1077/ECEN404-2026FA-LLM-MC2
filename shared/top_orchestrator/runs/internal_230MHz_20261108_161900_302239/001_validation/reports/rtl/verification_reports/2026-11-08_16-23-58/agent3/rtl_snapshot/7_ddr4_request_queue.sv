`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH     = 4,
    parameter int SEL_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
) (
    input  logic                   clk,
    input  logic                   rst_n,
    input  logic                   enq_valid,
    input  logic [50:0]            enq_req,
    output logic                   enq_ready,
    input  logic                   deq_en,
    input  logic [SEL_WIDTH-1:0]   sel_idx,
    output logic [DEPTH*51-1:0]    req_array,
    output logic [DEPTH-1:0]       req_valid
);

    localparam int REQUEST_WIDTH = 51;

    typedef struct packed {
        logic [1:0]  bank;
        logic [9:0]  row;
        logic [5:0]  col;
        logic        is_write;
        logic [31:0] wdata;
    } request_t;

    // Unpacked view of the packed enqueue port
    request_t enq_req_s;

    // Stored state
    request_t           entries_q [DEPTH];
    logic [DEPTH-1:0]   valid_q;

    // Next-state
    request_t           entries_d [DEPTH];
    logic [DEPTH-1:0]   valid_d;

    // Control
    logic                 any_free;
    logic [SEL_WIDTH-1:0] first_free_idx;
    logic [SEL_WIDTH-1:0] insert_idx;
    logic                 reuse_slot;
    logic                 do_enq;

    assign enq_req_s = request_t'(enq_req);

    // Lowest-index free slot
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = '0;
        for (int i = 0; i < DEPTH; i++) begin
            if (!any_free && !valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // Insertion target, readiness and same-cycle reuse detection
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx;
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
        do_enq     = enq_valid && enq_ready;
    end

    // Explicit next-state ordering: dequeue clear first (unless reused), then enqueue write
    always_comb begin
        valid_d = valid_q;
        for (int i = 0; i < DEPTH; i++) begin
            entries_d[i] = entries_q[i];
        end

        if (deq_en && !reuse_slot) begin
            valid_d[sel_idx] = 1'b0;
        end

        if (do_enq) begin
            entries_d[insert_idx] = enq_req_s;
            valid_d[insert_idx]   = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= '0;
            for (int i = 0; i < DEPTH; i++) begin
                entries_q[i] <= '0;
            end
        end else begin
            valid_q <= valid_d;
            for (int i = 0; i < DEPTH; i++) begin
                entries_q[i] <= entries_d[i];
            end
        end
    end

    // Outputs
    always_comb begin
        req_array = '0;
        for (int i = 0; i < DEPTH; i++) begin
            req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH] = entries_q[i];
        end
    end

    assign req_valid = valid_q;

endmodule