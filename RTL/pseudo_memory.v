module pseudo_memory (
    // Clock and write-enable for the single write port.
    input         clk,
    input         we,

    // Read addresses for matrices A and B, and write address for matrix C.
    input  [5:0]  addr_a,
    input  [5:0]  addr_b,
    input  [5:0]  addr_w,

    // Value to be written into memory when 'we' is asserted.
    input  [15:0] write_data,

    // Combinational read data outputs.
    output [15:0] data_a,
    output [15:0] data_b
);

    // Simple 64-word memory used by the simulation.
    // Layout in this design:
    //   0..15   : matrix A (4x4)
    //   16..31  : matrix B (4x4)
    //   32..47  : matrix C (4x4 result)
    //   48..63  : unused / spare
    reg [15:0] mem [0:63];

    initial begin
        // The contents below match the provided matrix_memory.mif file so the
        // functional simulation uses the same matrices described in the lab.
        // Matrix A = values 1 to 16 in row-major order.
        mem[0]  = 16'h0001; mem[1]  = 16'h0002; mem[2]  = 16'h0003; mem[3]  = 16'h0004;
        mem[4]  = 16'h0005; mem[5]  = 16'h0006; mem[6]  = 16'h0007; mem[7]  = 16'h0008;
        mem[8]  = 16'h0009; mem[9]  = 16'h000A; mem[10] = 16'h000B; mem[11] = 16'h000C;
        mem[12] = 16'h000D; mem[13] = 16'h000E; mem[14] = 16'h000F; mem[15] = 16'h0010;

        // Matrix B = 4x4 identity matrix.
        mem[16] = 16'h0001; mem[17] = 16'h0000; mem[18] = 16'h0000; mem[19] = 16'h0000;
        mem[20] = 16'h0000; mem[21] = 16'h0001; mem[22] = 16'h0000; mem[23] = 16'h0000;
        mem[24] = 16'h0000; mem[25] = 16'h0000; mem[26] = 16'h0001; mem[27] = 16'h0000;
        mem[28] = 16'h0000; mem[29] = 16'h0000; mem[30] = 16'h0000; mem[31] = 16'h0001;

        // Matrix C starts cleared and will be overwritten by the design.
        mem[32] = 16'h0000; mem[33] = 16'h0000; mem[34] = 16'h0000; mem[35] = 16'h0000;
        mem[36] = 16'h0000; mem[37] = 16'h0000; mem[38] = 16'h0000; mem[39] = 16'h0000;
        mem[40] = 16'h0000; mem[41] = 16'h0000; mem[42] = 16'h0000; mem[43] = 16'h0000;
        mem[44] = 16'h0000; mem[45] = 16'h0000; mem[46] = 16'h0000; mem[47] = 16'h0000;

        // Remaining memory locations are unused in this test setup.
        mem[48] = 16'h0000; mem[49] = 16'h0000; mem[50] = 16'h0000; mem[51] = 16'h0000;
        mem[52] = 16'h0000; mem[53] = 16'h0000; mem[54] = 16'h0000; mem[55] = 16'h0000;
        mem[56] = 16'h0000; mem[57] = 16'h0000; mem[58] = 16'h0000; mem[59] = 16'h0000;
        mem[60] = 16'h0000; mem[61] = 16'h0000; mem[62] = 16'h0000; mem[63] = 16'h0000;
    end

    // Asynchronous read behavior: data changes immediately with the address.
    assign data_a = mem[addr_a];
    assign data_b = mem[addr_b];

    always @(posedge clk) begin
        if (we) begin
            // Synchronous write behavior: store result on the active clock edge.
            mem[addr_w] <= write_data;
        end
    end

endmodule
