# Verilog Matrix Multiplication Accelerator

**Verilog HDL | RTL Architecture | Digital Arithmetic | Hardware Verification**

An independently developed instruction-driven 4 × 4 matrix multiplication engine developed for Advanced Digital Systems (COE424L) at the American University of Sharjah. The design integrates a dedicated finite-state controller, multiply-accumulate datapath, instruction decoder and shared memory into a modular hardware system.

## Individual contribution

I independently implemented the entire project, from controller and datapath design to memory initialization, top-level integration and the verification testbench.

## System architecture

```mermaid
flowchart LR
    IR[24-bit instruction] --> DEC[Instruction register and decoder]
    DEC --> CU[Seven-state control unit]
    DEC --> DP[Datapath]
    CU -->|Control signals| DP
    DP -->|Loop boundary flags| CU
    DP -->|Read addresses| MEM[64 x 16-bit memory]
    MEM -->|Matrix operands| DP
    DP -->|Write address and result| MEM
    CU -->|Write enable| MEM
    CU --> DONE[Done]
```

## Key specifications

| Feature | Implementation |
| --- | --- |
| Matrix dimensions | 4 × 4 |
| Instruction width | 24 bits |
| Opcode | 0001 |
| Address width | 6 bits |
| Memory | 64 words × 16 bits |
| Arithmetic | Unsigned multiply-accumulate, 16-bit result |
| Control | Seven-state FSM |
| Memory ports | Two asynchronous reads and one synchronous write |
| Operations per matrix | 64 multiply-accumulate steps |

## Computational method

Each output element is the dot product of a row of A and a column of B:

$$C_{ij} = \\sum_{k=0}^{3} A_{ik}B_{kj}$$

The datapath uses three two-bit counters to traverse rows, columns and terms. A reusable accumulator computes one output element at a time, while the controller sequences initialization, arithmetic and write-back.

### Address generation

Matrices use row-major storage.

| Operand | Address expression |
| --- | --- |
| A | Base A + 4i + k |
| B | Base B + 4k + j |
| C | Base C + 4i + j |

## Control unit

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Init: Valid start
    Init --> MAC
    MAC --> NextK
    NextK --> MAC: More terms
    NextK --> WriteC: Last term
    WriteC --> NextElement
    NextElement --> Init: More elements
    NextElement --> Done: Last element
    Done --> Idle: Start released
```

The controller coordinates instruction loading, counter updates, accumulation, memory writes and completion signaling.

## Instruction format

| Bits | Field |
| --- | --- |
| 23:20 | Opcode (0001) |
| 19:14 | Matrix A base address |
| 13:8 | Matrix B base address |
| 7:2 | Matrix C base address |
| 1:0 | Reserved (00) |

Example: `0001_000000_010000_100000_00` selects the matrix multiplication operation with A at address 0, B at address 16 and C at address 32.

## Memory organization

```mermaid
flowchart TD
    A["0–15: Matrix A (16 words)"]
    B["16–31: Matrix B (16 words)"]
    C["32–47: Matrix C (16 words)"]
    D["48–63: Spare memory (16 words)"]
    A --- B --- C --- D
```

## Source modules

| File | Responsibility |
| --- | --- |
| [control_unit.v](RTL/control_unit.v) | FSM and control signal generation |
| [datapath_unit.v](RTL/datapath_unit.v) | Loop counters, address generation and multiply-accumulate arithmetic |
| [matrix_mult_top.v](RTL/matrix_mult_top.v) | Instruction decoding and integration of hardware modules |
| [pseudo_memory.v](RTL/pseudo_memory.v) | Shared memory model |
| [matrix_memory.mif](RTL/matrix_memory.mif) | Matrix initialization data |
| [tb_matrix_mult_top.v](RTL/tb_matrix_mult_top.v) | Self-checking identity-matrix testbench |

## Verification strategy

The testbench initializes A with the values 1 through 16 and B as the identity matrix. It sends a valid instruction, waits for the completion signal, and compares all sixteen output words against the expected values.

### Expected reference result

```text
 1   2   3   4
 5   6   7   8
 9  10  11  12
13  14  15  16
```

Because A × I = A, this reference test exercises the full matrix traversal and write-back sequence. The testbench prints a pass/fail message based on its comparisons. The values above are the expected result, not a newly captured simulation.

## Running the simulation

With Icarus Verilog:

```sh
iverilog -g2012 -s tb_matrix_mult_top -o matrix_sim RTL/*.v
vvp matrix_sim
```

With Questa, compile the five Verilog source files, select `tb_matrix_mult_top` as the simulation top, and run to completion.

## Design considerations

The architecture uses fixed-size unsigned matrices and 16-bit modular arithmetic. Matrix base addresses must fit the memory and keep the output separate from the inputs. The included self-checking identity-matrix testbench provides a reproducible functional reference. Additional verification cases would include non-identity matrices, arithmetic overflow and address boundaries; synthesis performance is not characterized here.

## Skills demonstrated

**Verilog HDL · RTL design · Controller/datapath partitioning · Instruction decoding · FSM design · Memory interfacing · Digital arithmetic · Testbench development**

## Author

Rouda Alawadhi — Computer Engineering, American University of Sharjah.

Independently implemented academic laboratory project. 
