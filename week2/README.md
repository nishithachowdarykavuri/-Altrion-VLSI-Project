Week 2 – Clock Domain Crossing (CDC) Building Blocks

"Verilog" (https://img.shields.io/badge/Language-Verilog-blue)
"Platform" (https://img.shields.io/badge/Platform-EDA%20Playground-orange)
"Project" (https://img.shields.io/badge/Project-CDC%20Building%20Blocks-green)

1. Project Overview

Clock Domain Crossing (CDC) is an important concept in digital system design. It occurs when a signal is transferred from one clock domain to another clock domain operating independently.

When asynchronous signals are sampled by a destination clock, timing violations may occur, potentially causing metastability and unreliable operation.

This project focuses on implementing and verifying essential CDC building blocks using Verilog HDL.

The project includes:

1. Two-Flop Synchronizer
2. Binary-to-Gray Code Converter
3. Gray-to-Binary Code Converter
4. Gray Code Transition Verification
5. Asynchronous FIFO Block Diagram

The main objective is to understand synchronization techniques and Gray code conversion used in asynchronous digital systems.

---

2. Project Objectives

- Understand Clock Domain Crossing and its importance.
- Design a parameterized Two-Flop Synchronizer.
- Understand metastability and how synchronization reduces its propagation probability.
- Implement Binary-to-Gray code conversion.
- Implement Gray-to-Binary code conversion.
- Verify the single-bit transition property of Gray code.
- Develop a Verilog testbench for functional verification.
- Draw an Asynchronous FIFO block diagram showing independent write and read clock domains.

---

3. Design Specifications

Module| Parameter| Default Value
Two-Flop Synchronizer| WIDTH| 1
Binary-to-Gray Converter| WIDTH| 4
Gray-to-Binary Converter| WIDTH| 4

Reset Specifications

The Two-Flop Synchronizer uses:

- Reset Type: Asynchronous Reset
- Reset Polarity: Active Low
- Reset Value: Zero
- Clock Edge: Positive Edge

---

4. Requirement 1 – Two-Flop Synchronizer

Objective

To transfer an asynchronous input signal safely into a destination clock domain.

Design Description

A Two-Flop Synchronizer consists of two flip-flops connected in series. Both flip-flops operate using the destination clock.

Working Principle

1. The asynchronous input is sampled by the first flip-flop.
2. The first flip-flop output is connected to the second flip-flop input.
3. The second flip-flop samples the first flip-flop output on the next destination clock edge.
4. The synchronized output is taken from the second flip-flop.

Metastability

Metastability is a temporary unstable condition that may occur when an input changes close to the active clock edge and violates setup or hold timing requirements.

The first flip-flop may enter a metastable state. The second flip-flop provides additional settling time before the signal is used by destination logic.

Why Is a Two-Flop Synchronizer Required?

It reduces the probability of metastability propagating into the destination clock domain.

Important Note: A synchronizer reduces metastability risk but cannot completely eliminate metastability. A two-flop synchronizer is generally suitable for single-bit control signals. Multi-bit data transfers require additional CDC techniques.

Implemented File: "two_flop_sync.v"

---

5. Requirement 2 – Binary-to-Gray Code Converter

Objective

To convert a binary number into its equivalent Gray code.

Design Description

Gray code is a binary numeral system in which consecutive values differ by only one bit.

The conversion is implemented using the XOR operation.

Conversion Formula

"Gray = Binary XOR (Binary >> 1)"

Where:

- Binary is the input binary number.
- "Binary >> 1" represents a right-shifted binary value.
- XOR generates the corresponding Gray code.

Example

Binary Input| Gray Output
0000| 0000
0001| 0001
0010| 0011
0011| 0010
0100| 0110
0101| 0111
0110| 0101
0111| 0100
1000| 1100

Why Is Gray Code Used?

When multiple bits of a binary pointer change simultaneously, a destination clock domain may sample an intermediate combination.

Gray code ensures that only one bit changes between consecutive values, reducing ambiguity during pointer synchronization.

Gray-coded pointers are commonly used in asynchronous FIFO designs.

Implemented File: "binary_to_gray.v"

---

6. Requirement 3 – Gray-to-Binary Code Converter

Objective

To convert Gray code back into its corresponding binary representation.

Design Description

The conversion is performed using cumulative XOR operations.

Conversion Rules

1. The most significant binary bit is equal to the most significant Gray bit.
2. Each remaining binary bit is obtained by XORing the previous binary bit with the corresponding Gray bit.

Conversion Formula

"Binary[MSB] = Gray[MSB]"

"Binary[i] = Binary[i+1] XOR Gray[i]"

Example

Given Gray Code:

"1110"

Step-by-step conversion:

- B3 = G3 = 1
- B2 = B3 XOR G2 = 1 XOR 1 = 0
- B1 = B2 XOR G1 = 0 XOR 1 = 1
- B0 = B1 XOR G0 = 1 XOR 0 = 1

Final Binary Output: "1011"

Why Is It Required?

It allows the receiving logic to recover the binary representation of a synchronized Gray-coded pointer when binary values are needed for internal operations.

Implemented File: "gray_to_binary.v"

---

7. Requirement 4 – Gray Code Transition Verification

Objective

To verify that consecutive Gray code values differ by exactly one bit.

Verification Method

A Verilog testbench is developed to verify the functionality of the converters and the Gray code transition property.

Testbench Operations

1. Generate all 16 possible 4-bit binary input combinations.
2. Convert each binary input into Gray code.
3. Convert the Gray code back into binary.
4. Compare the recovered binary value with the original input.
5. Compare consecutive Gray code values.
6. Verify that exactly one bit changes between consecutive values.
7. Check the Two-Flop Synchronizer operation across destination clock edges.

Verification Condition

"count_ones(current_gray XOR previous_gray) == 1"

The XOR operation identifies the bits that changed between two consecutive Gray code values.

If the number of changed bits is exactly one, the transition satisfies the Gray code property.

Verification Coverage

Test| Verification
Binary-to-Gray| Checks correct Gray code generation
Gray-to-Binary| Checks recovery of original binary value
Round-trip Conversion| Checks input and recovered output
Gray Transition| Checks exactly one bit changes
Synchronizer| Checks two-stage synchronization behavior

Testbench File: "tb_week2.v"

---

8. Requirement 5 – Asynchronous FIFO Block Diagram

Objective

To draw an Asynchronous FIFO block diagram showing independent write and read clock domains.

Block Diagram

"Asynchronous FIFO Block Diagram" (async_fifo_block_diagram.png)

Architecture Description

An Asynchronous FIFO is used to transfer data between two independent clock domains.

It consists of two main clock domains.

A. Write Clock Domain

- Operates using the write clock ("wr_clk").
- Accepts incoming data.
- Writes data into FIFO memory.
- Maintains the binary write pointer.
- Converts the binary write pointer into Gray code.
- Synchronizes the Gray-coded read pointer received from the read clock domain.
- Uses pointer comparison logic to generate the Full condition.

B. Read Clock Domain

- Operates using the read clock ("rd_clk").
- Reads stored data from FIFO memory.
- Maintains the binary read pointer.
- Converts the binary read pointer into Gray code.
- Synchronizes the Gray-coded write pointer received from the write clock domain.
- Uses pointer comparison logic to generate the Empty condition.

Role of Gray Code Synchronization

The binary write pointer is converted into Gray code before being transferred to the read clock domain.

Similarly, the binary read pointer is converted into Gray code before being transferred to the write clock domain.

The synchronized pointers are used by the respective domains for Full and Empty detection.

Since consecutive Gray code values differ by only one bit, Gray coding helps reduce ambiguity during asynchronous pointer synchronization.

Important: This project implements and verifies individual CDC building blocks and provides a conceptual Asynchronous FIFO architecture diagram. It does not claim to implement a complete asynchronous FIFO RTL design.

---

9. Simulation Environment

Parameter| Value
Hardware Description Language| Verilog HDL
Simulation Platform| EDA Playground
Clock Period| 10 ns
Binary Input Width| 4 bits
Binary Test Cases| 16

Simulation Result

The simulation result is captured in the following image.

"Simulation Result" (week2_simulation_result.png)

Waveform

The waveform provides a visual representation of the signals and their behavior during simulation.

"Simulation Waveform" (week2_waveform.png)

The testbench is designed to check the converter outputs, Gray code transitions, and Two-Flop Synchronizer behavior.

---

10. Project File Structure

The project contains the following files:

Week2-CDC/
│
├── two_flop_sync.v
├── binary_to_gray.v
├── gray_to_binary.v
├── tb_week2.v
│
├── week2_simulation_result.png
├── week2_waveform.png
├── async_fifo_block_diagram.png
│
└── README.md

---

11. Tools and Technologies Used

- Hardware Description Language: Verilog HDL
- Simulation Platform: EDA Playground
- Verification: Verilog Testbench
- Version Control: Git and GitHub

---

12. Limitations

- A Two-Flop Synchronizer reduces the probability of metastability propagation but does not eliminate metastability completely.
- The implemented synchronizer is intended for single-bit signal synchronization.
- Multi-bit CDC transfers require additional techniques to maintain data coherency.
- RTL simulation cannot reproduce actual hardware metastability.
- The project demonstrates individual CDC building blocks and a conceptual Asynchronous FIFO architecture, not a complete asynchronous FIFO RTL implementation.

---

13. Future Enhancements

- Implement a complete Asynchronous FIFO using Verilog HDL.
- Add independent write and read clock generation.
- Implement FIFO Full and Empty detection logic.
- Verify simultaneous read and write operations.
- Add more test cases for reset and pointer synchronization.
- Perform additional CDC verification.

---

14. Key Learning Outcomes

Through this project, the following concepts were implemented and understood:

- Clock Domain Crossing fundamentals.
- Metastability and Two-Flop Synchronization.
- Binary-to-Gray code conversion.
- Gray-to-Binary code conversion.
- Single-bit Gray code transition verification.
- Gray-coded pointer synchronization.
- Independent write and read clock domains in asynchronous FIFO architecture.
- Functional verification using a Verilog testbench.

---

15. Conclusion

This project demonstrates the design and verification of fundamental Clock Domain Crossing building blocks using Verilog HDL.

The Two-Flop Synchronizer reduces the risk of metastability propagation, while Gray code converters support reliable pointer synchronization between independent clock domains.

The Verilog testbench verifies the converter functionality and checks the single-bit transition property of Gray code.

The Asynchronous FIFO block diagram illustrates how these CDC techniques are used in practical digital system architectures.

Overall, this project provides a foundation for understanding reliable Clock Domain Crossing techniques in digital design.

---

Project: Week 2 – CDC Building Blocks
Language: Verilog HDL
Simulation Platform: EDA Playground
Version Control: GitHub