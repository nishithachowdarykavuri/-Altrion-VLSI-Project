# CDC-Safe Asynchronous FIFO (Verilog RTL)

This project was developed over 4 weeks as part of the **Altrion Winter Cohort 01**, progressing from a synchronous FIFO baseline to a fully verified, Clock-Domain Crossing (CDC) safe Asynchronous FIFO design synthesized with Yosys.

---

## 4-Week Development Progress

| Week | Focus Area | Key Tasks & Deliverables |
| :--- | :--- | :--- |
| **Week 1** | **Synchronous FIFO Baseline** | Parameterized FIFO (`DEPTH` & `WIDTH`), write/read pointers, `full` and `empty` flags, simultaneous read/write handling, fill-to-full / drain-to-empty / write-when-full tests, extra pointer bit trick explanation. *Deliverable:* Sync FIFO RTL, testbench & waveforms. |
| **Week 2** | **CDC Building Blocks** | Two-flop synchronizer RTL, metastability explanation, binary-to-Gray and Gray-to-binary converters, testbench proving consecutive Gray codes differ by only 1 bit, async FIFO dual-clock block diagram. *Deliverable:* Synchronizer & Gray converter RTL, tests & block diagram. |
| **Week 3** | **Asynchronous FIFO RTL** | Separate write and read clock domains with independent resets, passing Gray pointers across domains via synchronizers, `full` flag generation in write domain & `empty` flag in read domain, simulation with unrelated clocks (50 MHz and 33.33 MHz). *Deliverable:* Async FIFO RTL & dual-clock waveforms. |
| **Week 4** | **Verification Sign-off & Synthesis** | Randomized testbench with queue/scoreboard model, thousands of random cycles with random clock ratios and bursts, corner-case coverage counters (`full`, `empty`, simultaneous access) with `PASS/FAIL` summary, Yosys synthesis, assumptions & limitations. *Deliverable:* Public repo, verification log, synthesis report & demo video. |

---

## Key Technical Concepts Covered

* **Extra Pointer Bit Trick (Week 1):** Using an extra MSB on write and read pointers to clearly distinguish between the `full` and `empty` states when pointer addresses wrap around and match.
* **Metastability & 2-FF Synchronizer (Week 2):** Passing cross-domain control signals through two back-to-back flip-flops to minimize metastability propagation.
* **Gray-Code Pointers (Week 2 & 3):** Encoding pointers in Gray code so only one bit changes per increment, preventing multi-bit sampling skew across unrelated clock domains (`50 MHz` write / `33.33 MHz` read).
* **Self-Checking Verification & Synthesis (Week 4):** Automated scoreboard verification across corner cases and gate-level synthesis using Yosys.

---

## Architecture & Module Structure (Week 3)
* `async_fifo.v` — Top-level Asynchronous FIFO module
* `fifomem.v` — Dual-port memory array
* `sync_2ff.v` — Two-flip-flop synchronizer (`sync_r2w`, `sync_w2r`)
* `wptr_full.v` — Write pointer & `full` flag logic (write clock domain)
* `rptr_empty.v` — Read pointer & `empty` flag logic (read clock domain)
* `tb_async_fifo.v` — Dual-clock testbench (50 MHz write / 33.33 MHz read)

---

## Tools Used
* **HDL:** Verilog
* **Simulation & Waveforms:** EDA Playground, EPWave / GTKWave
* **Synthesis:** Yosys

---

## Demo & Artifacts
* **Waveforms:** EPWave / GTKWave screenshots included in respective week folders.
* **Demo Video:** https://drive.google.com/file/d/1ATCsnSfYRy3FaDzG9QPrRnkBN8WTJqGo/view?usp=sharing
