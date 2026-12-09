# 8-Bit Pipelined CPU

<p align="center">   <strong>A MIPS-like 8-bit processor implemented in Verilog HDL</strong> </p>

<p align="center">   <img src="https://img.shields.io/badge/HDL-Verilog-blue?style=for-the-badge" alt="Verilog">   <img src="https://img.shields.io/badge/Architecture-8--Bit-orange?style=for-the-badge" alt="8-bit">   <img src="https://img.shields.io/badge/Pipeline-5--Stage-success?style=for-the-badge" alt="5-stage pipeline">   <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="MIT License"> </p>

## Overview

This project presents the design and implementation of an **8-bit MIPS-like pipelined processor** using Verilog HDL.

The processor features a five-stage pipeline architecture, a dedicated ALU, a register file, instruction and data memories, and mechanisms for handling pipeline hazards.

The main goal is to explore processor architecture and digital design concepts through a modular, testable hardware implementation.

## Architecture

The processor uses a classic five-stage pipeline:

```
        ┌─────┐   ┌─────┐   ┌─────┐   ┌─────┐   ┌─────┐
        │ IF  │ → │ ID  │ → │ EX  │ → │ MEM │ → │ WB  │
        └─────┘   └─────┘   └─────┘   └─────┘   └─────┘
```

| Stage | Name               | Description                                                  |
| ----- | ------------------ | ------------------------------------------------------------ |
| IF    | Instruction Fetch  | Fetches instructions from instruction memory.                |
| ID    | Instruction Decode | Decodes instructions and reads register operands.            |
| EX    | Execute            | Performs ALU operations and evaluates branch conditions.     |
| MEM   | Memory Access      | Handles data memory operations.                              |
| WB    | Write Back         | Writes execution or memory results back to the register file. |

## Key Features

- **8-bit datapath:** A compact processor architecture with 8-bit data operations.
- **Five-stage pipeline:** Separates instruction execution into five stages.
- **Arithmetic Logic Unit:** Supports arithmetic and logical operations with Carry, Zero, and Negative flags.
- **Register File:** A four-entry register bank with read bypass functionality.
- **Instruction and Data Memory:** Separate memory arrays for instruction and data access.
- **Data Forwarding:** Reduces data dependencies and unnecessary pipeline stalls.
- **Hazard Detection:** Handles pipeline data hazards through stall control.
- **Branching Support:** Supports conditional and unconditional control-flow changes.
- **Pipeline Control:** Includes mechanisms for handling stalls and flushing instructions.

## Internal Components

The design is organized into modular hardware components:

| Component                 | Responsibility                                           |
| ------------------------- | -------------------------------------------------------- |
| ALU                       | Arithmetic and logical operations                        |
| Register File             | Register storage and operand access                      |
| Instruction Memory        | Instruction storage and fetching                         |
| Data Memory               | Data read and write operations                           |
| Pipeline Datapath         | Coordinates instruction execution across pipeline stages |
| Hazard / Forwarding Logic | Handles dependencies between instructions                |
| Control Logic             | Coordinates processor operations and pipeline behavior   |

## Verification & Testing

The project includes dedicated testbenches for individual hardware modules and an end-to-end pipeline integration test.

Verification covers:

- ALU functionality and status flags.
- Register file operations and read bypass.
- Instruction and data memory behavior.
- Pipeline integration and instruction execution.
- Data forwarding and hazard handling.

The testbenches are designed to validate the processor at both component and system levels.

## Project Documentation

For a detailed explanation of the processor design, implementation, modules, and testing process, see:

[**📘 Full Project Documentation — DOC_proj3.html**](DOC_proj3.html)

## Technologies

- Verilog HDL
- Digital Logic Design
- Computer Architecture
- Pipelined Processor Design
- Hardware Verification and Testbenches

## License

This project is distributed under the **MIT License**. See the [LICENSE](LICENSE) file for details.

<p align="center">   <strong>Designed and implemented by <a href="https://github.com/Arshanhp">Arshan</a></strong> </p>