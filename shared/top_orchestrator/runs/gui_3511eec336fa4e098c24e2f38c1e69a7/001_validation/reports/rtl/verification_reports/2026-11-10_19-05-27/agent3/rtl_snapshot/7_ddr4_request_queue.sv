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
    output logic [(DEPTH*51)-1:0]                       req_array,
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
    request_t              entries_q [DEPTH];
    logic [DEPTH-1:0]      valid_q;

    // Next-state (combinational, non-storing)
    request_t              entries_next [DEPTH];
    logic [DEPTH-1:0]      valid_next;

    // Helper signals
    request_t              enq_req_s;
    logic                  any_free;
    logic                  found_free;
    logic [SEL_WIDTH-1:0]  first_free_idx;
    logic [SEL_WIDTH-1:0]  insert_idx;
    logic                  reuse_slot;
    logic                  enq_fire;

    // Unpack packed vector port into request_t
    always_comb begin
        enq_req_s = enq_req;
    end

    // Lowest-index free slot search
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
        insert_idx = any_free ? first_free_idx : sel_idx;
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
        enq_fire   = enq_valid && enq_ready;
    end

    // Explicit next-state ordering: dequeue clear first (guarded), then enqueue write wins
    always_comb begin
        valid_next = valid_q;
        for (int i = 0; i < DEPTH; i++) begin
            entries_next[i] = entries_q[i];
        end

        if (deq_en && !reuse_slot) begin
            valid_next[sel_idx] = 1'b0;
        end

        if (enq_fire) begin
            entries_next[insert_idx] = enq_req_s;
            valid_next[insert_idx]   = 1'b1;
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

    // Outputs
    always_comb begin
        req_valid = valid_q;
        req_array = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int i = 0; i < DEPTH; i++) begin
            req_array[(i*REQUEST_WIDTH) +: REQUEST_WIDTH] = entries_q[i];
        end
    end

endmodule