# Verilog Matrix Multiplication Accelerator

A 4 × 4 matrix multiplication hardware design developed for Advanced Digital Systems (COE424L) at the American University of Sharjah.

## Individual contribution

I independently completed the full project implementation, including the control unit, datapath, memory model, top-level integration and verification testbench.

## Architecture

The design uses a multicycle finite-state machine and a reusable multiply-accumulate datapath to compute the 16 elements of the result matrix.

```mermaid
flowchart LR
    IR[24-bit instruction] --> TOP[Instruction register and decoder]
    TOP --> CU[Control unit FSM]
    TOP --> DP[Datapath and address generation]
    CU -->|Control signals| DP
    DP -->|Loop boundary flags| CU
    DP -->|Read addresses| MEM[64 x 16-bit memory]
    MEM -->|Matrix operands| DP
    DP -->|Result and write address| MEM
    CU -->|Write enable| MEM
    CU --> DONE[Done]
```

## Technical specifications

| Feature | Implementation |
| --- | --- |
| Matrix dimensions | 4 × 4 |
| Instruction width | 24 bits |
| Opcode | 0001 |
| Address width | 6 bits |
| Memory | 64 words, 16 bits per word |
| Arithmetic | Unsigned multiply-accumulate, retaining the lower 16 bits |
| Controller | Seven-state FSM |
| Memory access | Two asynchronous read ports and one synchronous write port |

## Instruction format

| Bits | Field |
| --- | --- |
| 23:20 | Opcode |
| 19:14 | Matrix A base address |
| 13:8 | Matrix B base address |
| 7:2 | Matrix C base address |
| 1:0 | Reserved (00) |

## Verification

The supplied testbench initializes A with values 1 through 16 and B as the identity matrix. It checks all sixteen result words against A. The memory model initializes its contents directly in Verilog; the MIF is a separate matching initialization artifact.

To simulate with Questa, compile the five Verilog files in the RTL directory, select `tb_matrix_mult_top` as the simulation top, and run until completion. Alternatively, with Icarus Verilog installed:

```sh
iverilog -g2012 -s tb_matrix_mult_top -o matrix_sim RTL/*.v
vvp matrix_sim
```

## Scope and limitations

This is a fixed-size, sequential matrix multiplication design. Results are truncated to 16 bits; there is no overflow flag. Base addresses must be chosen so matrices fit in memory and do not overwrite input data. The supplied identity-matrix test is not exhaustive. No independent simulation, synthesis timing, FPGA deployment or performance benchmark has been verified for this portfolio.

## Academic context

Advanced Digital Systems laboratory project, American University of Sharjah. The implementation is my individual work. Original reports and student identifiers are excluded; redistribution remains subject to university requirements.
