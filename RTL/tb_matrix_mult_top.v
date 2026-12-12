`timescale 1ns/1ps

module tb_matrix_mult_top;

    // Testbench stimulus signals.
    reg clk;
    reg reset;
    reg start;
    reg [23:0] IR_in;

    // Testbench observation signal.
    wire done;

    // Used to print the result matrix contents.
    integer idx;

    // Device under test.
    matrix_mult_top dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .IR_in(IR_in),
        .done(done)
    );

    // Generate a free-running clock with a 20 ns period.
    always #10 clk = ~clk;

    initial begin
        // Apply initial conditions.
        clk = 1'b0;
        reset = 1'b1;
        start = 1'b0;

        // Instruction format:
        // [23:20] opcode
        // [19:14] base address of A
        // [13:8]  base address of B
        // [7:2]   base address of C
        // [1:0]   reserved bits
        //
        // This instruction means:
        // opcode = 0001 (matrix multiply)
        // A starts at address 0
        // B starts at address 16
        // C starts at address 32
        IR_in = 24'b0001_000000_010000_100000_00;

        // Hold reset for a short time so all registers initialize.
        #40;
        reset = 1'b0;

        // Give the design a clean one-cycle start pulse.
        #20;
        start = 1'b1;

        #20;
        start = 1'b0;

        // Wait for the hardware to finish the whole multiplication.
        wait (done == 1'b1);
        #20;

        // Print result matrix C, which is expected to be stored at addresses 32..47.
        $display("Matrix C contents from addresses 32 to 47:");
        for (idx = 32; idx < 48; idx = idx + 1) begin
            $display("mem[%0d] = %h", idx, dut.u_pseudo_memory.mem[idx]);
        end

        // B is initialized as the identity matrix, so A x B should equal A.
        // The test passes when C matches the original values of A.
        if ((dut.u_pseudo_memory.mem[32] == 16'h0001) &&
            (dut.u_pseudo_memory.mem[33] == 16'h0002) &&
            (dut.u_pseudo_memory.mem[34] == 16'h0003) &&
            (dut.u_pseudo_memory.mem[35] == 16'h0004) &&
            (dut.u_pseudo_memory.mem[36] == 16'h0005) &&
            (dut.u_pseudo_memory.mem[37] == 16'h0006) &&
            (dut.u_pseudo_memory.mem[38] == 16'h0007) &&
            (dut.u_pseudo_memory.mem[39] == 16'h0008) &&
            (dut.u_pseudo_memory.mem[40] == 16'h0009) &&
            (dut.u_pseudo_memory.mem[41] == 16'h000A) &&
            (dut.u_pseudo_memory.mem[42] == 16'h000B) &&
            (dut.u_pseudo_memory.mem[43] == 16'h000C) &&
            (dut.u_pseudo_memory.mem[44] == 16'h000D) &&
            (dut.u_pseudo_memory.mem[45] == 16'h000E) &&
            (dut.u_pseudo_memory.mem[46] == 16'h000F) &&
            (dut.u_pseudo_memory.mem[47] == 16'h0010)) begin
            $display("TEST PASSED: C matches A for identity matrix B.");
        end else begin
            $display("TEST FAILED: C does not match the expected result.");
        end

        #20;
        // End the simulation cleanly.
        $finish;
    end

endmodule
