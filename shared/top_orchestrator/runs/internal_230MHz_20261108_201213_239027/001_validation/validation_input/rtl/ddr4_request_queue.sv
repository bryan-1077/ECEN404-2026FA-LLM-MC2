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
    request_t                  enq_req_s;

    // Storage
    request_t                  entries   [DEPTH];
    logic [DEPTH-1:0]          valid_q;

    // Control / helper signals
    logic                      any_free;
    logic [SEL_WIDTH-1:0]      first_free_idx;
    logic [SEL_WIDTH-1:0]      insert_idx;
    logic                      reuse_slot;
    logic                      enq_fire;

    assign enq_req_s = enq_req;

    // Lowest-index free slot search
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = '0;
        for (int i = 0; i < DEPTH; i++) begin
            if (!any_free && !valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // Insert index: lowest free slot, else the slot freed by deq_en
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx;
    end

    // Ready when any slot is free, or when deq_en frees sel_idx this cycle
    always_comb begin
        enq_ready = any_free || deq_en;
    end

    always_comb begin
        enq_fire   = enq_valid && enq_ready;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
    end

    // Sequential state: explicit next-state ordering, enqueue wins on same index
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= '0;
            for (int r = 0; r < DEPTH; r++) begin
                entries[r] <= '0;
            end
        end else begin
            if (deq_en && !reuse_slot) begin
                valid_q[sel_idx] <= 1'b0;
            end
            if (enq_fire) begin
                entries[insert_idx] <= enq_req_s;
                valid_q[insert_idx] <= 1'b1;
            end
        end
    end

    // Outputs
    always_comb begin
        req_array = '0;
        for (int o = 0; o < DEPTH; o++) begin
            req_array[o*REQUEST_WIDTH +: REQUEST_WIDTH] = entries[o];
        end
    end

    always_comb begin
        req_valid = valid_q;
    end

endmodule