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

    // Unpacked view of the packed input port
    request_t                  enq_req_s;

    // Stored state
    request_t                  entries      [DEPTH];
    logic     [DEPTH-1:0]      valid_q;

    // Next-state
    request_t                  next_entries [DEPTH];
    logic     [DEPTH-1:0]      next_valid;

    // Selection / control
    logic                      any_free;
    logic [SEL_WIDTH-1:0]      first_free_idx;
    logic [SEL_WIDTH-1:0]      insert_idx;
    logic                      reuse_slot;

    // Packed port -> request_t (widths match: 51 bits)
    always_comb begin
        enq_req_s = enq_req;
    end

    // Lowest-index free slot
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

    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx;
    end

    always_comb begin
        enq_ready  = any_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
    end

    // Explicit next-state ordering: dequeue clear is suppressed by reuse_slot,
    // enqueue write applies last so a same-index enqueue wins.
    always_comb begin
        next_valid = valid_q;
        for (int j = 0; j < DEPTH; j++) begin
            next_entries[j] = entries[j];
        end

        if (deq_en && !reuse_slot) begin
            next_valid[sel_idx] = 1'b0;
        end

        if (enq_valid && enq_ready) begin
            next_entries[insert_idx] = enq_req_s;
            next_valid[insert_idx]   = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int k = 0; k < DEPTH; k++) begin
                entries[k] <= '0;
            end
        end else begin
            valid_q <= next_valid;
            for (int k = 0; k < DEPTH; k++) begin
                entries[k] <= next_entries[k];
            end
        end
    end

    // Outputs
    always_comb begin
        req_array = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int m = 0; m < DEPTH; m++) begin
            req_array[m*REQUEST_WIDTH +: REQUEST_WIDTH] = entries[m];
        end
    end

    always_comb begin
        req_valid = valid_q;
    end

endmodule