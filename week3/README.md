# 🔄 Week 3: CDC-Safe Asynchronous FIFO (Verilog RTL)

![HDL](https://img.shields.io/badge/HDL-Verilog-blue)
![Simulator](https://img.shields.io/badge/Simulator-Icarus%20Verilog-brightgreen)
![Platform](https://img.shields.io/badge/Platform-EDA%20Playground-orange)
![Status](https://img.shields.io/badge/Status-Verified-success)

A modular, synthesizable, **Clock Domain Crossing (CDC) safe Asynchronous FIFO** designed in Verilog HDL for the **Altrion Week 3** assignment. It reliably transfers 8-bit data between two completely unrelated clock domains—a **50 MHz write clock (`wclk`)** and a **33 MHz read clock (`rclk`)**—with zero data loss and full metastability protection.

---

## 🎯 Assignment Requirements Checklist

- [x] Separate **write (`wclk`)** and **read (`rclk`)** clock domains with independent resets (`wrst_n`, `rrst_n`).
- [x] Pass **Gray-coded pointers** across clock domains through **2-flip-flop synchronizers**.
- [x] Generate **`wfull`** strictly in the write clock domain and **`rempty`** strictly in the read clock domain.
- [x] Simulate using **unrelated clocks** (`50 MHz` write / `33 MHz` read).
- [x] Submit modular RTL, testbench, waveforms, and verification output inside `week3/`.

---

## 🏗️ Architecture Block Diagram

Based on the industry-standard **Clifford Cummings Asynchronous FIFO** architecture:

                    +-------------------------------------------+
   wdata [7:0] ---->|                                           |----> rdata [7:0]
   winc        ---->|             fifomem (16 x 8)              |
                    |          (Dual-Port RAM Array)            |
                    +----^---------------------------------^----+
                         | waddr [3:0]                     | raddr [3:0]
        +----------------+----------------+ +--------------+----------------+
        |           wptr_full             | |          rptr_empty           |
  wclk >|  - Binary & Gray write pointer  | |  - Binary & Gray read pointer |< rclk
 wrst_n>|  - Pessimistic wfull generation | |  - Pessimistic rempty gen     |< rrst_n
  winc >|                                 | |                               |< rinc
        +----^-----------------------+----+ +----+---------------------^----+
             | wq2_rptr [4:0]        |           |                     | rq2_wptr [4:0]
             |                       | wptr      | rptr                |
             |      +------------+   | [4:0]     | [4:0]   +------------+
             +------|  sync_r2w  |<--+-----------+-------->|  sync_w2r  |
                    |  (2-FF in  |                         |  (2-FF in  |
                    |   wclk)    |                         |   rclk)    |
                    +------------+                         +------------+

---

## 📂 Repository Structure

| File | Description |
| :--- | :--- |
| `sync_2ff.v` | Reusable 2-flip-flop synchronizer for safe CDC pointer crossing. |
| `fifomem.v` | Dual-port memory buffer (8-bit data width, 16-entry depth). |
| `wptr_full.v` | Write binary/Gray pointer logic and `wfull` flag generation (`wclk` domain). |
| `rptr_empty.v` | Read binary/Gray pointer logic and `rempty` flag generation (`rclk` domain). |
| `async_fifo.v` | Top-level wrapper integrating memory, pointer blocks, and synchronizers. |
| `tb_async_fifo.v` | Edge-driven testbench with unrelated 50 MHz & 33 MHz clocks (no `#1` hacks). |
| `waveform.png` | EPWave timing waveform verifying clocks, Gray pointers, data, and flags. |
| `simulation_output.png` | Simulation console output confirming `FULL`, `EMPTY`, and clean exit. |

---

## ⚙️ Design Specifications & CDC Logic

| Parameter / Signal | Specification |
| :--- | :--- |
| **Data Width (`DSIZE`)** | 8 bits (`[7:0]`) |
| **Address Width (`ASIZE`)** | 4 bits (`[3:0]`) → **Depth = 16 entries** |
| **Pointer Width** | 5 bits (`[4:0]`) — extra MSB distinguishes Full vs. Empty |
| **Write Clock (`wclk`)** | **50 MHz** (`20 ns` period) |
| **Read Clock (`rclk`)** | **~33 MHz** (`30.3 ns` period) |
| **Reset Scheme** | Independent active-low asynchronous resets (`wrst_n`, `rrst_n`) |
| **Full Condition (Write Domain)** | `wgraynext == {~wq2_rptr[4:3], wq2_rptr[2:0]}` |
| **Empty Condition (Read Domain)** | `rgraynext == rq2_wptr` |

---

## 🧪 Verification & Simulation Results

Simulated using **Icarus Verilog** (`-Wall -g2012`) on **EDA Playground** with clean edge-driven stimulus (`@(negedge wclk)` / `@(negedge rclk)`):

| Test Scenario | Expected Behavior | Actual Result | Status |
| :--- | :--- | :--- | :---: |
| **Independent Reset** | `wfull = 0`, `rempty = 1`, pointers = `0` | Both domains reset cleanly on their own clocks | ✅ Pass |
| **Burst Write (Fill)** | Write `0x01`–`0x10`, assert `wfull`, block extra writes | `wfull` triggered at iteration 17 (`480 ns`) & 18 (`500 ns`) | ✅ Pass |
| **CDC Pointer Crossing** | Only 1 bit changes per Gray code step across 2 FFs | `wptr` & `rptr` follow `0→1→3→2→6→7→5...` cleanly | ✅ Pass |
| **Burst Read (Drain)** | Read `0x01`–`0x10` in order, assert `rempty`, block extra reads | `rempty` triggered at iteration 17 (`1121 ns`) & 18 (`1151 ns`) | ✅ Pass |

---

## 📊 Waveforms & Console Output

### EPWave Timing Waveform
![Async FIFO Waveform](waveform.png)

### Simulation Console Output
![Simulation Output](simulation_output.png)

---

## 🚀 How to Run

1. Open **EDA Playground** and select **Icarus Verilog** with **SystemVerilog/Verilog**.
2. Paste `sync_2ff.v`, `fifomem.v`, `wptr_full.v`, `rptr_empty.v`, and `async_fifo.v` into `design.sv` (with `` `timescale 1ns/1ps `` at line 1).
3. Paste `tb_async_fifo.v` into `testbench.sv`.
4. Check **Open EPWave after run** and click **Run**.

---

## 💡 Key Learnings

- **Gray Code for CDC:** Multi-bit binary pointers can corrupt during sampling across asynchronous clocks; Gray code guarantees only **one bit transitions per count**, preventing invalid intermediate pointer values.
- **Metastability Mitigation:** Passing Gray pointers through **2-FF synchronizers (`sync_2ff`)** gives metastable signals a full clock cycle to settle before being used in flag comparison logic.
- **Pessimistic Flags:** Comparing local next pointers against **synchronized** remote pointers guarantees safe **pessimistic** `wfull` and `rempty` flags—they may stay asserted slightly longer than strictly necessary, completely preventing FIFO overflow or underflow.
- **Clean Verification:** Avoiding arbitrary `#1` delays in favor of edge-synchronized testbench stimulus (`@(negedge clk)`) eliminates simulation race conditions.