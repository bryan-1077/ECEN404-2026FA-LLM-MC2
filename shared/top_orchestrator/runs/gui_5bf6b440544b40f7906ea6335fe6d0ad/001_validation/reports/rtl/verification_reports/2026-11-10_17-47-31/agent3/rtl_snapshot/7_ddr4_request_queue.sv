`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic                                              clk,
    input  logic                                              deq_en,
    output logic                                              enq_ready,
    input  logic [50:0]                                       enq_req,
    input  logic                                              enq_valid,
    output logic [DEPTH*51-1:0]                               req_array,
    output logic [DEPTH-1:0]                                  req_valid,
    input  logic                                              rst_n,
    input  logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0]     sel_idx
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

    // Unpacked view of the incoming packed request port
    request_t                  enq_req_s;

    // Stored state
    request_t                  entries_q    [DEPTH];
    logic [DEPTH-1:0]          req_valid_q;

    // Next-state
    request_t                  entries_next [DEPTH];
    logic [DEPTH-1:0]          req_valid_next;

    // Helper signals
    logic [DEPTH-1:0]          free_mask;
    logic                      any_free;
    logic [SEL_WIDTH-1:0]      first_free_idx;
    logic [SEL_WIDTH-1:0]      insert_idx;
    logic                      reuse_slot;
    logic                      enq_fire;
    logic [DEPTH*51-1:0]       req_array_c;

    // Unpack packed vector port into request_t
    always_comb begin
        enq_req_s.bank     = enq_req[50:49];
        enq_req_s.row      = enq_req[48:39];
        enq_req_s.col      = enq_req[38:33];
        enq_req_s.is_write = enq_req[32];
        enq_req_s.wdata    = enq_req[31:0];
    end

    // Free slot detection and insertion index selection
    always_comb begin
        free_mask      = ~req_valid_q;
        any_free       = |free_mask;
        first_free_idx = {SEL_WIDTH{1'b0}};
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (free_mask[i]) begin
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx;
        enq_ready  = any_free || deq_en;
        enq_fire   = enq_valid && enq_ready;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
    end

    // Explicit next-state ordering: dequeue clear first (guarded), then enqueue write wins
    always_comb begin
        req_valid_next = req_valid_q;
        for (int j = 0; j < DEPTH; j++) begin
            entries_next[j] = entries_q[j];
        end

        if (deq_en && !reuse_slot) begin
            req_valid_next[sel_idx] = 1'b0;
        end

        if (enq_fire) begin
            entries_next[insert_idx]    = enq_req_s;
            req_valid_next[insert_idx]  = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            req_valid_q <= {DEPTH{1'b0}};
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= '0;
            end
        end else begin
            req_valid_q <= req_valid_next;
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= entries_next[k];
            end
        end
    end

    // Pack stored entries back into packed vector output
    always_comb begin
        req_array_c = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            req_array_c[m*REQUEST_WIDTH +: REQUEST_WIDTH] = entries_q[m];
        end
    end

    always_comb begin
        req_array = req_array_c;
        req_valid = req_valid_q;
    end

endmodule