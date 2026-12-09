`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         enq_valid,
    input  logic [50:0]  enq_req,
    output logic         enq_ready,
    input  logic         deq_en,
    input  logic [1:0]   sel_idx,
    output logic [203:0] req_array,
    output logic [3:0]   req_valid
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

    // Unpacked view of the packed input request payload
    request_t enq_req_s;

    // Storage
    request_t                entry_q    [DEPTH];
    logic [DEPTH-1:0]        valid_q;
    logic [DEPTH-1:0]        valid_next;

    // Control / selection signals
    logic                    found_free;
    logic [SEL_WIDTH-1:0]    first_free_idx;
    logic [SEL_WIDTH-1:0]    insert_idx;
    logic [SEL_WIDTH-1:0]    sel_idx_int;
    logic                    reuse_slot;
    logic                    enq_fire;

    // Packed vector port unpacked into request_t (widths match)
    always_comb begin
        enq_req_s = request_t'(enq_req);
    end

    // Narrow the externally sized select index to the internal index width
    always_comb begin
        sel_idx_int = sel_idx[SEL_WIDTH-1:0];
    end

    // Lowest-index free slot search
    always_comb begin
        found_free     = 1'b0;
        first_free_idx = '0;
        for (int i = 0; i < DEPTH; i++) begin
            if (!found_free && !valid_q[i]) begin
                found_free     = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // Insert index, readiness, same-cycle reuse detection
    always_comb begin
        insert_idx = found_free ? first_free_idx : sel_idx_int;
        enq_ready  = found_free || deq_en;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx_int);
        enq_fire   = enq_valid && enq_ready;
    end

    // Explicit next-state for validity bits: dequeue clear is suppressed on reuse
    always_comb begin
        valid_next = valid_q;
        if (deq_en && !reuse_slot) begin
            valid_next[sel_idx_int] = 1'b0;
        end
        if (enq_fire) begin
            valid_next[insert_idx] = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int j = 0; j < DEPTH; j++) begin
                entry_q[j] <= '0;
            end
        end else begin
            valid_q <= valid_next;
            if (enq_fire) begin
                entry_q[insert_idx] <= enq_req_s;
            end
        end
    end

    // Pack stored entries back into the packed vector output
    always_comb begin
        req_array = {204{1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            req_array[(k*REQUEST_WIDTH) +: REQUEST_WIDTH] = REQUEST_WIDTH'(entry_q[k]);
        end
    end

    always_comb begin
        req_valid = 4'(valid_q);
    end

endmodule