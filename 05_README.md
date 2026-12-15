Synchronous FIFO Design using Verilog HDL

1. Project Overview

This project implements an 8-bit Synchronous FIFO (First-In First-Out) using Verilog Hardware Description Language (HDL).

The design demonstrates fundamental digital design concepts, including synchronous data storage, read and write operations, and FIFO status monitoring.

2. Design Specifications

Parameter| Value
Data Width| 8 bits
FIFO Depth| 8 entries
Address Width| 3 bits
Clock| Single synchronous clock
Reset| Synchronous FIFO reset

3. Design Architecture

The project consists of two Verilog modules:

- sync_fifo.v – RTL implementation of the synchronous FIFO.
- tb_sync_fifo.v – Testbench used to verify FIFO functionality.

4. Functional Features

- Synchronous reset operation.
- Data write operation.
- Data read operation.
- FIFO FULL status detection.
- FIFO EMPTY status detection.
- Write attempt when FIFO is FULL.
- Read attempt when FIFO is EMPTY.
- Simultaneous read and write operation.

5. Verification Environment

The design was simulated using the following tools:

- EDA Playground – Online HDL simulation environment.
- Icarus Verilog – Verilog simulator.
- EPWave – Waveform visualization.
- VCD – Simulation waveform file format.

6. Simulation and Results

The testbench was used to exercise the following scenarios:

1. Reset verification.
2. Writing eight data values.
3. Reading eight data values.
4. FULL condition testing.
5. Write attempt during FULL condition.
6. EMPTY condition testing.
7. Read attempt during EMPTY condition.
8. Simultaneous read and write testing.

Simulation completed successfully and waveform activity was observed in EPWave.

Note: Simultaneous read and write functionality was exercised; detailed functional verification is pending.

7. Project Status

- RTL Design: Completed
- Testbench Development: Completed
- Basic Simulation: Completed
- Waveform Analysis: Completed
- Functional Verification: In Progress
- Documentation: In Progress

8. Learning Outcomes

Through this project, I gained practical experience in:

- Verilog RTL design.
- Testbench development.
- Synchronous digital circuit operation.
- FIFO read and write functionality.
- Simulation and waveform analysis.

9. Author

kavuri Nishitha Chowdary
Third-Year B.Tech – Electronics and Communication Engineering (ECE)