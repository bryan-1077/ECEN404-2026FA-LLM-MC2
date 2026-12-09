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

    // Unpacked view of the packed request port
    request_t                enq_req_unpacked;

    // Storage
    request_t                entries_q    [DEPTH-1:0];
    logic [DEPTH-1:0]        req_valid_q;

    // Next-state
    request_t                entries_next [DEPTH-1:0];
    logic [DEPTH-1:0]        req_valid_next;

    // Control
    logic                    any_free;
    logic                    free_found;
    logic [SEL_WIDTH-1:0]    first_free_idx;
    logic [SEL_WIDTH-1:0]    insert_idx;
    logic                    reuse_slot;
    logic                    do_enq;

    assign enq_req_unpacked = enq_req;

    // Lowest-index free slot search
    always_comb begin
        free_found     = 1'b0;
        first_free_idx = '0;
        for (int i = 0; i < DEPTH; i++) begin
            if (!free_found && !req_valid_q[i]) begin
                free_found     = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    always_comb begin
        any_free   = |(~req_valid_q);
        insert_idx = free_found ? first_free_idx : sel_idx;
        enq_ready  = any_free || deq_en;
        do_enq     = enq_valid && enq_ready;
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
    end

    // Explicit next-state ordering: dequeue clear first, enqueue wins on same index
    always_comb begin
        req_valid_next = req_valid_q;
        for (int j = 0; j < DEPTH; j++) begin
            entries_next[j] = entries_q[j];
        end

        if (deq_en && !reuse_slot) begin
            req_valid_next[sel_idx] = 1'b0;
        end

        if (do_enq) begin
            entries_next[insert_idx]   = enq_req_unpacked;
            req_valid_next[insert_idx] = 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            req_valid_q <= '0;
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= '0;
            end
        end else begin
            req_valid_q <= req_valid_next;
            for (int m = 0; m < DEPTH; m++) begin
                entries_q[m] <= entries_next[m];
            end
        end
    end

    always_comb begin
        req_array = '0;
        for (int n = 0; n < DEPTH; n++) begin
            req_array[n*REQUEST_WIDTH +: REQUEST_WIDTH] = entries_q[n];
        end
    end

    assign req_valid = req_valid_q;

endmodule