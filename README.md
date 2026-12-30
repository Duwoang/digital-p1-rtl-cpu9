# 9-bit Multi-Cycle Processor in SystemVerilog (V1 → V3)

[![ci](https://github.com/Duwoang/digital-p1-rtl-cpu9/actions/workflows/ci.yml/badge.svg)](https://github.com/Duwoang/digital-p1-rtl-cpu9/actions/workflows/ci.yml)

Course-based RTL project (HCMUT digital design labs, adapted from the Intel FPGA University Program processor exercises), taken further on the verification and timing side. It goes from 8-bit datapaths and FSMs (Labs 1–3) to a 9-bit multi-cycle processor built in three versions (**V1 shared bus → V2 PC + RAM → V3 FPU**); every version must keep passing the previous instruction suites.

Author: **DungHoang**, Electronics & Telecommunications student at HCMUT. Companion projects: [verilog-datapath-arithmetic](https://github.com/Duwoang/verilog-datapath-arithmetic) (architecture comparison), [digital-p2-uart-fifo-ip](https://github.com/Duwoang/digital-p2-uart-fifo-ip) (UART IP, verification), [digital-p3-apb3-timer-pwm](https://github.com/Duwoang/digital-p3-apb3-timer-pwm) (bus peripheral, timing constraints and STA), [digital-p4-async-fifo-cdc](https://github.com/Duwoang/digital-p4-async-fifo-cdc) (async FIFO, CDC).

## At a Glance

| | |
| :--- | :--- |
| **Design** | Labs 1–3: 8-bit adder / multiplier / ALU, 9-state FSM in 3 encodings, Morse encoder, 8-bit floating-point adder. Labs 4–6: 9-bit CPU with 8 instructions (`mv`, `mvi`, `add`, `sub`, `ld`, `st`, `mvnz`, `addf`), PC in `R7`, synchronous RAM, memory-mapped LEDs, 9-bit FPU |
| **Verification** | 21 / 21 testbenches pass (Verilator 5.020); an independent instruction-set simulator (ISS) checks all 512 memory words and the cycle count of every CPU program; exhaustive FPU sweeps; 12 / 12 CPU mutants + 4 / 4 FSM mutants caught; 18 / 18 X-randomized reset runs; lint clean on all 7 labs |
| **FPGA** (Quartus 18.1, Cyclone V `5CSXFC6D6F31C6`) | 15 targets synthesize; 50 MHz STA for the V2 and V3 systems |

Status per lab: [STATUS.md](STATUS.md) · bug log: [notes/bugs.md](notes/bugs.md) · tool versions: [docs/TOOLCHAIN.md](docs/TOOLCHAIN.md)

## Key Results

| Result | Value | Evidence |
| :--- | :--- | :--- |
| FPU exhaustive sweeps | 8-bit: 131,072 cases, 9-bit: 524,288 cases, 0 mismatches | [fpu8 log](results/labs_lab3_fpu8__tb_fpu8.log) · [fpu9 log](results/labs_lab6_cpu_v3__tb_fpu9.log) |
| CPU V2 system | 119.69 MHz `Fmax`, 135 registers, 1,152 memory bits | [Quartus notes](results/quartus/README.md) |
| CPU V3 system, timing fix | 58.52 → 93.23 MHz `Fmax` (+59%), 163 registers | [critical path](results/quartus/lab6_top_sys__critical_path.txt) · [Quartus notes](results/quartus/README.md) |
| FSM encoding (Lab 2) | user-encoded: 4 registers, 5 ALUTs vs one-hot: 8 registers, 12 ALUTs | [user-encoded](results/quartus/lab2_fsm_bin_user__fsm_binary_user.map.rpt) · [one-hot](results/quartus/lab2_fsm_bin_onehot__fsm_binary_onehot.map.rpt) |
| Mutation / X-randomization | 12 / 12 + 4 / 4 mutants caught; 18 / 18 X-random runs pass | [mutation log](results/labs_cpu__mutation_check.log) · [X-random log](results/labs_cpu__xrand_check.log) |

The V3 timing fix: v1.0 fed the FPU's second operand straight from the bus, so one cycle held `IR → decoder → bus → FPU → GF`. v1.1 registers that operand in `BF` first. `addf` takes 7 cycles instead of 6, and the whole CPU runs 1.59× faster (about 1.37× net for `addf` itself).

## Architecture Evolution

| Step | What was added | Takeaway | Where |
| :--- | :--- | :--- | :--- |
| **Labs 1–2** | 8-bit datapaths, 9-state FSM (one-hot, modified one-hot, binary), shift-register detector, Morse encoder | Carry vs signed overflow; FSM encoding changes area | [lab1](labs/lab1_accum_mult) · [lab2](labs/lab2_fsm_morse) |
| **Lab 3** | Combinational 8-bit floating-point adder / subtractor | Rounding, overflow and underflow rules must be fixed before writing RTL | [lab3](labs/lab3_fpu8) |
| **Lab 4 → V1** | Shared-bus CPU, `T0–T3` FSM, counter + 32×9 ROM | Each instruction maps to fixed cycle-by-cycle micro-operations | [lab4](labs/lab4_cpu_v1) |
| **Lab 5 → V2** | `R7` as PC, synchronous 128×9 RAM, `ld` / `st` / `mvnz`, 2-flip-flop `Run` synchronizer, LED register | Synchronous RAM forces a wait cycle in the fetch (`T0–T2`) | [lab5](labs/lab5_cpu_v2) |
| **Lab 6 → V3** | Combinational 9-bit FPU, `AF` / `BF` / `GF` registers, `addf` | Registering both FPU operands takes the bus off the critical path | [lab6](labs/lab6_cpu_v3) |

![CPU V3 datapath](labs/lab6_cpu_v3/docs/diagram_v3_datapath.png)

## Verification Approach

- **Two layers per testbench:** hand-computed directed cases, plus an exhaustive sweep (FPUs), a 20,000-cycle random run against a model (FSMs) or the ISS (CPUs).
- **ISS for the CPU:** each program runs on the RTL and on an independent instruction-set simulator; all 512 memory words and the total cycle count must match, so timing bugs fail even when the final data is right.
- **Regression across versions:** V2 reruns the V1 suite and Lab 4's program; V3 reruns the whole V2 suite.
- **Mutation checks:** `scripts/mutation_check_cpu.sh` injects 12 known bugs in 6 classes (opcode, bus, timing, memory, FPU, reset) and expects each to fail; one extra mutant (`st` skipping `T5`) is shown to be harmless.
- **X-randomization:** 6 CPU / system testbenches × 3 seeds with `+verilator+rand+reset+2`, so no test depends on registers starting at 0.
- `scripts/regress.sh` counts a testbench as PASS only with exit code 0, `ALL PASS` and no `FAIL` line.

## Specifications & Assumptions

- **Instruction format:** 9-bit `IIIXXXYYY` (opcode, `Rx`, `Ry`); in V2 / V3, `mvi` takes its immediate from the next memory word.
- **Cycles per instruction (V2 / V3, including the 3-cycle fetch):** `mv`, `mvnz`: 4; `mvi`, `add`, `sub`, `ld`, `st`: 6; `addf` (V3 v1.1): 7.
- **Memory map (V2 / V3):** address bits `A8A7 = 00` → RAM, `01` → LED register.
- **9-bit FPU policy:** `[8]` sign, `[7:4]` exponent (bias 7), `[3:0]` fraction; no guard bits, truncation, underflow flushed to 0, overflow above exponent 14. The handout does not specify this policy, so it is an assumption documented per lab.
- **Reset and port names:** repository modules use `rst_n`; Lab 2 keeps `resetn` and Labs 4–6 keep `Resetn` to match the handout port names.

## Limitations

- Functional simulation and Cyclone V synthesis + STA only: no board run (no kit), no Quartus RTL Viewer captures.
- V3 `Fmax` (93.23 MHz) is still below 100 MHz; the critical path now lies inside the combinational FPU (`BF → FPU → GF`).
- The FPU policy (truncation, underflow flush) is a documented assumption, not IEEE-754 behavior.

## What I Learned

1. **Synchronous memory changes the control FSM.** A RAM that registers its address needs a wait cycle before the instruction can be latched, which is why fetch takes 3 cycles.
2. **Check timing, not just final data.** Removing the FSM reset still passed when tests compared only final memory; adding the ISS cycle-count check (and X-randomized reset) made the bug fail.
3. **Read the critical path before changing the design.** V3's path ran through instruction decode and the bus into the FPU; registering one operand (`BF`) raised `Fmax` by 59% for one extra cycle on `addf`.
4. **Tools disagree on SystemVerilog.** Code that Verilator accepted failed in Quartus 18.1 (`for (genvar ...)` outside `generate`, `foreach` in `initial`), and a module named `dff` was silently replaced by a Quartus primitive.
5. **A regression script can lie.** `regress.sh` once ignored the simulator's exit code; a crash after the `ALL PASS` line would have counted as a pass.

## Sources & AI Assistance

- **Sources:** F. Vahid, *Digital Design* (chapters 3–5); course Pre-Labs and Labs 1–6 (HCMUT), not redistributed here. Labs 4–6 follow the course adaptation of the Intel FPGA University Program processor exercises; code given in the handouts (`regn`, `dec3to8`, the ROM template) is marked as such in the source comments.
- **AI assistance:** AI tools (Claude) helped write the initial testbenches, the ISS / reference models, the automation scripts, starter RTL skeletons and diagrams. The v1.1 V3 timing fix (`BF` register, `T6` step) was implemented with AI assistance and re-verified with the full regression, mutation and X-randomization suites. The micro-operation tables, design assumptions, completion of the RTL from the skeletons, and the simulation and STA analysis are the author's own work, re-run end to end.

## Quick Start

```bash
make regress                                         # all 21 testbenches + 7 lints, logs in results/
make sim D=labs/lab5_cpu_v2 T=tb_v2_proc             # one testbench (add WAVE=1 for a VCD)
bash scripts/mutation_check_cpu.sh                   # CPU fault-injection check
bash scripts/xrand_check_cpu.sh                      # X-randomized reset runs
```

Quartus: `powershell -ExecutionPolicy Bypass -File scripts\quartus_map_all.ps1` ([details](results/quartus/README.md)).

```text
common/       shared check macros, ISA / FPU reference models, CPU test harness with the ISS
labs/         lab0_smoke .. lab6_cpu_v3 (rtl/, tb/, docs/, mem/, README.md)
constraints/  Quartus timing constraints (50 MHz, shared by Labs 5 and 6)
docs/         toolchain notes and TikZ diagram sources
results/      simulation, mutation and X-random logs; Quartus reports
notes/        bug log
scripts/      regress, mutation and X-random checks, assembler (asm9.py), Quartus script
```
