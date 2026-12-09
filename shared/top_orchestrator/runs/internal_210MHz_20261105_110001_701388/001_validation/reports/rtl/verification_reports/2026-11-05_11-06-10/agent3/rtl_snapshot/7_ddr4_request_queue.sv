`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH     = 4,
    parameter int SEL_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH)
) (
    input  logic                   clk,
    input  logic                   rst_n,
    input  logic                   enq_valid,
    input  logic [51-1:0]          enq_req,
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
    request_t                enq_req_s;

    // Storage
    request_t                entries_q [DEPTH];
    logic [DEPTH-1:0]        valid_q;

    // Selection / control
    logic                    any_free;
    logic                    found_free;
    logic [SEL_WIDTH-1:0]    first_free_idx;
    logic [SEL_WIDTH-1:0]    insert_idx;
    logic                    reuse_slot;
    logic                    enq_accept;

    always_comb begin
        enq_req_s = request_t'(enq_req);
    end

    // Lowest-index free slot
    always_comb begin
        found_free     = 1'b0;
        first_free_idx = {SEL_WIDTH{1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            if (!found_free && !valid_q[i]) begin
                found_free     = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    always_comb begin
        any_free   = |(~valid_q);
        insert_idx = found_free ? first_free_idx : sel_idx;
        enq_ready  = any_free || deq_en;
        enq_accept = enq_valid && enq_ready;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
    end

    // Sequential state: entry payloads and validity
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int j = 0; j < DEPTH; j++) begin
                entries_q[j] <= '0;
            end
        end else begin
            // Dequeue clear is suppressed when the same index is being enqueued
            if (deq_en && !reuse_slot) begin
                valid_q[sel_idx] <= 1'b0;
            end
            // Enqueue wins on a same-index collision: entry stays valid with new payload
            if (enq_accept) begin
                entries_q[insert_idx] <= enq_req_s;
                valid_q[insert_idx]   <= 1'b1;
            end
        end
    end

    // Outputs
    always_comb begin
        req_valid = valid_q;
        req_array = {DEPTH*REQUEST_WIDTH{1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            req_array[k*REQUEST_WIDTH +: REQUEST_WIDTH] = entries_q[k];
        end
    end

endmodule