module control_unit (
    // System and command inputs.
    input  clk,
    input  reset,
    input  start,
    input  instr_valid,

    // Boundary flags from the datapath counters.
    input  i_last,
    input  j_last,
    input  k_last,

    // Control outputs that drive the datapath and memory write-back.
    output reg ir_load,
    output reg clr_i,
    output reg clr_j,
    output reg clr_k,
    output reg clr_sum,
    output reg inc_i,
    output reg inc_j,
    output reg inc_k,
    output reg accum_en,
    output reg mem_we,
    output reg done
);

    // Finite-state machine for stepping through one matrix multiplication
    // instruction over multiple clock cycles.
    //
    // State purpose:
    // S_IDLE      : wait for a valid start command
    // S_INIT      : prepare a new output element C[i][j]
    // S_MAC       : perform one multiply-accumulate step
    // S_NEXT_K    : either advance k or finish the dot product
    // S_WRITE_C   : store the completed sum into matrix C
    // S_NEXT_ELEM : move to the next output element
    // S_DONE      : signal completion until start is deasserted

    // The FSM follows the algorithmic flow:
    // load instruction -> clear partial sum -> perform four MAC operations
    // -> write C[i][j] -> advance indices -> repeat until all 16 elements
    // are produced.
    localparam [2:0]
        S_IDLE      = 3'd0,
        S_INIT      = 3'd1,
        S_MAC       = 3'd2,
        S_NEXT_K    = 3'd3,
        S_WRITE_C   = 3'd4,
        S_NEXT_ELEM = 3'd5,
        S_DONE      = 3'd6;

    reg [2:0] state;
    reg [2:0] next_state;

    // State register.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S_IDLE;
        end else begin
            state <= next_state;
        end
    end

    // Next-state logic: describes how the FSM moves from one phase to the next.
    always @(*) begin
        next_state = state;

        case (state)
            S_IDLE: begin
                // Start only when the instruction format is valid.
                if (start && instr_valid) begin
                    next_state = S_INIT;
                end
            end

            S_INIT: begin
                // After clearing k and sum, the first MAC can begin.
                next_state = S_MAC;
            end

            S_MAC: begin
                // One multiply-accumulate is performed per visit to this state.
                next_state = S_NEXT_K;
            end

            S_NEXT_K: begin
                // If k reached 3, the dot product is complete.
                if (k_last) begin
                    next_state = S_WRITE_C;
                end else begin
                    next_state = S_MAC;
                end
            end

            S_WRITE_C: begin
                // After writing one result, choose the next matrix element.
                next_state = S_NEXT_ELEM;
            end

            S_NEXT_ELEM: begin
                // Move across the row first, then advance to the next row.
                if (i_last && j_last) begin
                    next_state = S_DONE;
                end else begin
                    next_state = S_INIT;
                end
            end

            S_DONE: begin
                // Return to idle only after the external start pulse is released.
                if (!start) begin
                    next_state = S_IDLE;
                end
            end

            default: begin
                next_state = S_IDLE;
            end
        endcase
    end

    // Output logic: sets control signals for each state.
    always @(*) begin
        // Safe defaults. Only the signals needed in the current state are asserted.
        ir_load  = 1'b0;
        clr_i    = 1'b0;
        clr_j    = 1'b0;
        clr_k    = 1'b0;
        clr_sum  = 1'b0;
        inc_i    = 1'b0;
        inc_j    = 1'b0;
        inc_k    = 1'b0;
        accum_en = 1'b0;
        mem_we   = 1'b0;
        done     = 1'b0;

        case (state)
            S_IDLE: begin
                // Capture the instruction and reset all loop bookkeeping when a
                // new valid operation is accepted.
                ir_load = start && instr_valid;
                clr_i   = start && instr_valid;
                clr_j   = start && instr_valid;
                clr_k   = start && instr_valid;
                clr_sum = start && instr_valid;
            end

            S_INIT: begin
                // Every new C[i][j] starts with k = 0 and sum = 0.
                clr_k   = 1'b1;
                clr_sum = 1'b1;
            end

            S_MAC: begin
                // Enable accumulation of A[i][k] * B[k][j].
                accum_en = 1'b1;
            end

            S_NEXT_K: begin
                // Keep iterating through the dot product until the last term.
                if (!k_last) begin
                    inc_k = 1'b1;
                end
            end

            S_WRITE_C: begin
                // Write the completed sum into matrix C.
                mem_we = 1'b1;
            end

            S_NEXT_ELEM: begin
                // Prepare for the next C element.
                clr_k   = 1'b1;
                clr_sum = 1'b1;

                if (!j_last) begin
                    // Continue across the current row of C.
                    inc_j = 1'b1;
                end else if (!i_last) begin
                    // End of row: move to next row and reset column index.
                    clr_j = 1'b1;
                    inc_i = 1'b1;
                end
            end

            S_DONE: begin
                // Raise a completion flag for the testbench or outer system.
                done = 1'b1;
            end
        endcase
    end

endmodule
