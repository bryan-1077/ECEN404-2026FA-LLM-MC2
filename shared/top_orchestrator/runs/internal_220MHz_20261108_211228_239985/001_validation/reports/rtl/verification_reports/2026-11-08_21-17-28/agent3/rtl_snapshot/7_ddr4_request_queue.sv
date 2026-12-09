`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4,
    parameter int SEL_W = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
) (
    input  logic                       clk,
    input  logic                       rst_n,
    input  logic                       enq_valid,
    input  logic [50:0]                enq_req,
    output logic                       enq_ready,
    input  logic                       deq_en,
    input  logic [SEL_W-1:0]           sel_idx,
    output logic [DEPTH*51-1:0]        req_array,
    output logic [DEPTH-1:0]           req_valid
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

    request_t                 enq_req_unpacked;
    request_t                 entries_q [DEPTH];
    logic [DEPTH-1:0]         valid_q;

    logic                     any_free;
    logic [SEL_WIDTH-1:0]     first_free_idx;
    logic [SEL_WIDTH-1:0]     insert_idx;
    logic [SEL_WIDTH-1:0]     sel_idx_int;
    logic                     reuse_slot;
    logic                     do_enq;

    // Unpack the packed vector request port into request_t
    assign enq_req_unpacked = enq_req;

    // Internal selection index sized by SEL_WIDTH
    assign sel_idx_int = SEL_WIDTH'(sel_idx);

    // Lowest-index free slot detection
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = '0;
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (!valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // Insertion index, readiness, same-cycle reuse detection
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx_int;
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx_int);
        do_enq     = enq_valid && enq_ready;
    end

    // Storage update with explicit next-state ordering
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= '0;
            for (int i = 0; i < DEPTH; i++) begin
                entries_q[i] <= '0;
            end
        end else begin
            if (deq_en && !reuse_slot) begin
                valid_q[sel_idx_int] <= 1'b0;
            end
            if (do_enq) begin
                entries_q[insert_idx] <= enq_req_unpacked;
                valid_q[insert_idx]   <= 1'b1;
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