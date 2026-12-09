`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic                                              clk,
    input  logic                                              rst_n,
    input  logic                                              enq_valid,
    input  logic [50:0]                                       enq_req,
    output logic                                              enq_ready,
    input  logic                                              deq_en,
    input  logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0]     sel_idx,
    output logic [DEPTH*51-1:0]                               req_array,
    output logic [DEPTH-1:0]                                  req_valid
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

    request_t                entries      [DEPTH];
    request_t                entries_next [DEPTH];
    logic [DEPTH-1:0]        req_valid_next;

    request_t                enq_req_s;
    logic                    any_free;
    logic [SEL_WIDTH-1:0]    first_free_idx;
    logic [SEL_WIDTH-1:0]    insert_idx;
    logic                    reuse_slot;
    logic                    enq_fire;

    // Unpack packed vector port into request_t before policy logic
    // Widths match (REQUEST_WIDTH == 51), so use direct assignment (no cast)
    always_comb begin
        enq_req_s = enq_req;
    end

    // Lowest-index free slot detection
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = '0;
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (!req_valid[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // Readiness, insert index, same-cycle reuse detection
    always_comb begin
        enq_ready  = any_free || deq_en;
        insert_idx = any_free ? first_free_idx : sel_idx;
        enq_fire   = enq_valid && enq_ready;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
    end

    // Explicit next-state computation: enqueue wins on same-index collision
    always_comb begin
        req_valid_next = req_valid;
        for (int j = 0; j < DEPTH; j++) begin
            entries_next[j] = entries[j];
        end

        if (deq_en && !reuse_slot) begin
            req_valid_next[sel_idx] = 1'b0;
        end

        if (enq_fire) begin
            entries_next[insert_idx]   = enq_req_s;
            req_valid_next[insert_idx] = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            req_valid <= '0;
            for (int k = 0; k < DEPTH; k++) begin
                entries[k] <= '0;
            end
        end else begin
            req_valid <= req_valid_next;
            for (int m = 0; m < DEPTH; m++) begin
                entries[m] <= entries_next[m];
            end
        end
    end

    // Pack stored entries back into packed vector output
    always_comb begin
        req_array = '0;
        for (int n = 0; n < DEPTH; n++) begin
            req_array[n*REQUEST_WIDTH +: REQUEST_WIDTH] = entries[n];
        end
    end

endmodule