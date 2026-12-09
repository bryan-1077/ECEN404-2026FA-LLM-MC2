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
    output logic [DEPTH*51-1:0]                             req_array,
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

    // Unpacked view of the incoming packed request vector
    request_t                 enq_req_s;

    // Stored state
    request_t                 entries_q    [DEPTH-1:0];
    logic     [DEPTH-1:0]     valid_q;

    // Next-state
    request_t                 entries_d    [DEPTH-1:0];
    logic     [DEPTH-1:0]     valid_d;

    // Helper combinational signals
    logic     [DEPTH-1:0]     free_mask;
    logic                     any_free;
    logic [SEL_WIDTH-1:0]     first_free_idx;
    logic [SEL_WIDTH-1:0]     insert_idx;
    logic                     reuse_slot;

    always_comb begin
        enq_req_s.bank     = enq_req[50:49];
        enq_req_s.row      = enq_req[48:39];
        enq_req_s.col      = enq_req[38:33];
        enq_req_s.is_write = enq_req[32];
        enq_req_s.wdata    = enq_req[31:0];
    end

    // Free slot detection and lowest-index free slot
    always_comb begin
        free_mask      = ~valid_q;
        any_free       = |free_mask;
        first_free_idx = {SEL_WIDTH{1'b0}};
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (free_mask[i]) begin
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // Insert index, readiness and same-index reuse detection
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx;
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
    end

    // Explicit next-state computation: dequeue clear first, enqueue write wins
    always_comb begin
        for (int j = 0; j < DEPTH; j++) begin
            entries_d[j] = entries_q[j];
        end
        valid_d = valid_q;

        if (deq_en && !reuse_slot) begin
            valid_d[sel_idx] = 1'b0;
        end

        if (enq_valid && enq_ready) begin
            entries_d[insert_idx] = enq_req_s;
            valid_d[insert_idx]   = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= '0;
            end
        end else begin
            valid_q <= valid_d;
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= entries_d[k];
            end
        end
    end

    // Outputs
    always_comb begin
        req_array = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            req_array[m*REQUEST_WIDTH +: REQUEST_WIDTH] = entries_q[m];
        end
    end

    always_comb begin
        req_valid = valid_q;
    end

endmodule