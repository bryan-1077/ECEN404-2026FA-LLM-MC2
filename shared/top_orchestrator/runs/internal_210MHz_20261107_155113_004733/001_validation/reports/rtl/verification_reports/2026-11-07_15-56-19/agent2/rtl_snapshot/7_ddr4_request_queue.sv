`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic                                          clk,
    input  logic                                          rst_n,
    input  logic                                          enq_valid,
    input  logic [50:0]                                   enq_req,
    output logic                                          enq_ready,
    input  logic                                          deq_en,
    input  logic [(((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1):0] sel_idx,
    output logic [51*DEPTH-1:0]                           req_array,
    output logic [DEPTH-1:0]                              req_valid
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

    // Unpacked view of the packed input port (widths match: 51 bits)
    request_t                 enq_req_s;

    // Stored state
    request_t                 entries_q [DEPTH];
    logic     [DEPTH-1:0]     valid_q;

    // Next-state
    request_t                 entries_d [DEPTH];
    logic     [DEPTH-1:0]     valid_d;

    // Control / helper signals
    logic                     any_free;
    logic [SEL_WIDTH-1:0]     first_free_idx;
    logic [SEL_WIDTH-1:0]     insert_idx;
    logic                     reuse_slot;
    logic                     do_enq;

    assign enq_req_s = enq_req;

    // Lowest-index free slot search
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

    // Insertion index: lowest free slot, or sel_idx when full and dequeuing
    assign insert_idx = any_free ? first_free_idx : sel_idx;

    // Ready when a slot is free, or when deq_en frees sel_idx this cycle
    assign enq_ready  = any_free || deq_en;

    // Explicit same-cycle enqueue/dequeue reuse detection
    assign reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);

    assign do_enq     = enq_valid && enq_ready;

    // Next-state computation with explicit ordering: dequeue clear first,
    // then enqueue write (enqueue wins on same index)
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
            valid_q <= {DEPTH{1'b0}};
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
    assign req_valid = valid_q;

    always_comb begin
        req_array = {(51*DEPTH){1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            req_array[i*REQUEST_WIDTH +: REQUEST_WIDTH] = REQUEST_WIDTH'(entries_q[i]);
        end
    end

endmodule