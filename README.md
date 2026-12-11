# 16_Bit_RISC_CPU
Developed a 16-bit RISC processor using Verilog/SystemVerilog with a multicycle architecture. Instructions execute over multiple clock cycles, controlled by an FSM. Designed modular RTL blocks, verified each module using dedicated testbenches, and integrated them into a complete processor for simulation-based verification.

# 16-Bit RISC CPU Design using Verilog/SystemVerilog

## Overview

This project focuses on the design and implementation of a custom **16-bit RISC (Reduced Instruction Set Computer) Processor** using Verilog/SystemVerilog.

The processor is designed with a modular architecture, where individual hardware components work together to perform instruction fetching, decoding, execution and data processing.

The main objective is to understand processor architecture and develop practical RTL design skills through the implementation of a functional CPU.

## Architecture Specifications

| Parameter | Specification |
|---|---|
| Processor Type | RISC |
| Data Width | 16-bit |
| Instruction Width | 16-bit |
| Program Counter | 8-bit |
| Instruction Memory | 256 locations |
| Register File | 8 registers |
| Register Address Width | 3-bit |
| ALU Width | 16-bit |
| Instruction Formats | R-Type, I-Type, J-Type, O-Type |
| HDL | Verilog/SystemVerilog |

## Processor Architecture

The CPU consists of the following major functional units:

1. **Program Counter (PC):** Maintains the address of the next instruction and supports sequential execution, branching and jump operations.

2. **Instruction Memory:** Stores 16-bit instructions and provides instructions based on the program counter address.

3. **Instruction Register (IR):** Temporarily stores the fetched instruction for decoding and execution.

4. **Instruction Decoder:** Extracts opcode, destination register, source registers and immediate or target fields from the instruction.

5. **Register File:** Contains eight 16-bit general-purpose registers for storing operands and processing results.

6. **Immediate Generator:** Extends 6-bit immediate values and offsets to 16 bits using sign extension.

7. **Arithmetic Logic Unit (ALU):** Performs arithmetic and logical operations, including addition, subtraction, comparison and other supported operations.

8. **Control Unit:** Generates control signals required to coordinate processor operations.

## Instruction Formats

The processor supports four instruction formats:

| Format | Description |
|---|---|
| R-Type | Register-based operations |
| I-Type | Immediate-based operations |
| J-Type | Jump operations |
| O-Type | Other supported operations |

### Instruction Field Organization

- Opcode: `[15:12]`
- Destination Register (rd): `[11:9]`
- Source Register 1 (rs1): `[8:6]`
- Source Register 2 (rs2): `[5:3]`
- Immediate / Offset: `[5:0]`
- Jump Target: `[11:0]`

## Working Principle

The processor follows an instruction execution sequence:

1. **Fetch:** The Program Counter provides the address of the instruction stored in instruction memory.
2. **Decode:** The fetched instruction is stored in the Instruction Register and decoded.
3. **Register Read:** Required operands are obtained from the register file.
4. **Execute:** The ALU performs the required arithmetic or logical operation.
5. **Write Back:** The result is written into the destination register when required.
6. **PC Update:** The Program Counter is updated for sequential execution, branching or jumping.

## Tools and Technologies

- Verilog / SystemVerilog
- RTL Design
- EDA Playground
- Siemens Questa Simulator
- Digital Logic Design
- Computer Architecture

## Verification and Testing

Each functional module is verified independently using dedicated testbenches.

Verification focuses on:
- Program Counter operations
- Instruction fetching and decoding
- Register read and write operations
- Immediate generation
- ALU functionality
- Reset and control signal behavior
- Integration of processor modules

## Key Learning Outcomes

- Understanding of RISC processor architecture.
- Modular RTL design and implementation.
- Instruction encoding and decoding.
- Datapath and control unit design.
- Register file and ALU implementation.
- Functional simulation and debugging.
- Hardware design using Verilog/SystemVerilog.

## Future Improvements

- Complete integration of all processor modules.
- Support for additional instructions.
- Improved control unit and branch handling.
- Pipeline implementation.
- Hazard detection and forwarding.
- FPGA implementation and hardware validation.

## Author

**Sawan Kumar**

Electronics and Communication Engineering

**Areas of Interest:** RTL Design | Digital VLSI Design | Computer Architecture | Verilog/SystemVerilog

---

*This project is developed as a learning-oriented processor design project to strengthen RTL design and computer architecture fundamentals.*
