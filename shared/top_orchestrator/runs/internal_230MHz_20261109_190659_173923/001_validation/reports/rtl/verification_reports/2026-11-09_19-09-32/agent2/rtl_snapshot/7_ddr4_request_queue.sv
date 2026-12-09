`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic                                            clk,
    input  logic                                            rst_n,
    input  logic                                            enq_valid,
    input  logic [50:0]                                     enq_req,
    input  logic                                            deq_en,
    input  logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0]   sel_idx,
    output logic                                            enq_ready,
    output logic [(DEPTH*51)-1:0]                           req_array,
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

    // Stored state
    request_t              entries      [DEPTH];
    logic     [DEPTH-1:0]  req_valid_q;

    // Combinational helpers
    request_t                  enq_req_s;
    logic                      any_free;
    logic [SEL_WIDTH-1:0]      first_free_idx;
    logic [SEL_WIDTH-1:0]      insert_idx;
    logic                      reuse_slot;
    logic                      enq_fire;

    // Unpack packed vector port into request_t (widths match: 51 bits)
    always_comb begin
        enq_req_s = enq_req;
    end

    // Lowest-index free slot search
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = {SEL_WIDTH{1'b0}};
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (!req_valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    always_comb begin
        enq_ready  = any_free || deq_en;
        insert_idx = any_free ? first_free_idx : sel_idx;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
        enq_fire   = enq_valid && enq_ready;
    end

    // Sequential state with explicit next-state ordering
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            req_valid_q <= {DEPTH{1'b0}};
            for (int j = 0; j < DEPTH; j++) begin
                entries[j] <= '0;
            end
        end else begin
            // Dequeue clear is suppressed when the same slot is being reused
            if (deq_en && !reuse_slot) begin
                req_valid_q[sel_idx] <= 1'b0;
            end
            // Enqueue wins on same-index collision
            if (enq_fire) begin
                entries[insert_idx]     <= enq_req_s;
                req_valid_q[insert_idx] <= 1'b1;
            end
        end
    end

    // Outputs
    always_comb begin
        req_array = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int k = 0; k < DEPTH; k++) begin
            req_array[(k*REQUEST_WIDTH) +: REQUEST_WIDTH] = REQUEST_WIDTH'(entries[k]);
        end
    end

    assign req_valid = req_valid_q;

endmodule