`timescale 1ns/1ps
// GENERATED VIA DUAL-LLM FLOW
module ddr4_request_queue #(
    parameter int DEPTH = 4
) (
    input  logic                                      clk,
    input  logic                                      rst_n,
    input  logic                                      enq_valid,
    input  logic [50:0]                               enq_req,
    output logic                                      enq_ready,
    input  logic                                      deq_en,
    input  logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] sel_idx,
    output logic [(DEPTH*51)-1:0]                     req_array,
    output logic [DEPTH-1:0]                          req_valid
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

    // Unpacked view of the packed request input port
    request_t                 enq_req_unpacked;

    // Stored state
    request_t                 entries_q    [DEPTH];
    logic     [DEPTH-1:0]     valid_q;

    // Next-state (combinational, registered below)
    request_t                 entries_d    [DEPTH];
    logic     [DEPTH-1:0]     valid_d;

    // Control / helper signals
    logic                     any_free;
    logic [SEL_WIDTH-1:0]     first_free_idx;
    logic [SEL_WIDTH-1:0]     insert_idx;
    logic                     reuse_slot;
    logic                     enq_fire;

    // Explicitly sized reset value for a stored request entry
    request_t                 entry_reset_value;

    always_comb begin
        entry_reset_value.bank     = 2'b00;
        entry_reset_value.row      = 10'b0;
        entry_reset_value.col      = 6'b0;
        entry_reset_value.is_write = 1'b0;
        entry_reset_value.wdata    = 32'b0;
    end

    // Packed vector port unpacked into request_t (widths match: 51 bits)
    always_comb begin
        enq_req_unpacked = enq_req;
    end

    // Lowest-index free slot
    always_comb begin
        any_free       = 1'b0;
        first_free_idx = {SEL_WIDTH{1'b0}};
        for (int i = DEPTH-1; i >= 0; i--) begin
            if (!valid_q[i]) begin
                any_free       = 1'b1;
                first_free_idx = SEL_WIDTH'(i);
            end
        end
    end

    // Ready: any free entry, or deq_en frees sel_idx this cycle
    always_comb begin
        enq_ready = any_free || deq_en;
    end

    // Insertion index: lowest free slot, else sel_idx when full and deq_en
    always_comb begin
        insert_idx = any_free ? first_free_idx : sel_idx;
    end

    // Explicit same-cycle reuse detection
    always_comb begin
        reuse_slot = deq_en && enq_valid && (insert_idx == sel_idx);
        enq_fire   = enq_valid && enq_ready;
    end

    // Explicit next-state ordering: dequeue clear is suppressed by reuse_slot,
    // enqueue write is applied last so enqueue wins on same index.
    always_comb begin
        valid_d = valid_q;
        for (int m = 0; m < DEPTH; m++) begin
            entries_d[m] = entries_q[m];
        end

        if (deq_en && !reuse_slot) begin
            valid_d[sel_idx] = 1'b0;
        end

        if (enq_fire) begin
            entries_d[insert_idx] = enq_req_unpacked;
            valid_d[insert_idx]   = 1'b1;
        end
    end

    // Sequential state with synchronous active-low reset
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= {DEPTH{1'b0}};
            for (int k = 0; k < DEPTH; k++) begin
                entries_q[k] <= entry_reset_value;
            end
        end else begin
            valid_q <= valid_d;
            for (int n = 0; n < DEPTH; n++) begin
                entries_q[n] <= entries_d[n];
            end
        end
    end

    // Outputs
    always_comb begin
        req_array = {(DEPTH*REQUEST_WIDTH){1'b0}};
        for (int j = 0; j < DEPTH; j++) begin
            req_array[j*REQUEST_WIDTH +: REQUEST_WIDTH] = entries_q[j];
        end
    end

    always_comb begin
        req_valid = valid_q;
    end

endmodule