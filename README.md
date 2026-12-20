# 9-bit Multi-Cycle Processor in SystemVerilog (V1 → V3)

Course-based RTL project (HCMUT digital design labs, adapted from the Intel FPGA University Program processor exercises) taken further on the verification side. It moves from 8-bit datapaths and FSMs (Labs 1–3) to a 9-bit multi-cycle processor built in three versions (**V1 shared bus → V2 PC + RAM → V3 FPU integration**), where every upgrade must keep the previous instruction suites passing.

What this repository adds beyond the handouts (see AI Assistance below for who wrote what): an independent instruction-set simulator (ISS) that checks all `512` memory words and the cycle count of every program, exhaustive FPU sweeps, mutation (fault-injection) checks, X-randomized reset runs, and Quartus timing analysis of each CPU version. Every `PASS` below is backed by a committed log.

## Architecture Evolution (`V1 → V2 → V3`)

| Step | What was added | Core engineering takeaway | Where |
|---|---|---|---|
| **Lab 1–2** | 8-bit datapaths (`adder_n`, `mult8`, `alu8`), 9-state FSM (`one-hot`, `one-hot0`, `binary`), shift-reg detector, Morse encoder | Carry vs signed overflow; `User-Encoded` (`4` reg, `5` ALUT) vs `One-Hot` (`8` reg, `12` ALUT) trade-offs in Cyclone V | [`labs/lab1_accum_mult`](labs/lab1_accum_mult), [`labs/lab2_fsm_morse`](labs/lab2_fsm_morse) |
| **Lab 3** | Combinational 8-bit floating-point adder/subtractor (`fpu8_addsub`) | Bit-level arithmetic policies (`GUARD`, truncation, underflow flush, overflow) must be locked before coding RTL | [`labs/lab3_fpu8`](labs/lab3_fpu8) |
| **Lab 4 → V1** | 9-bit shared-bus CPU (`proc`), `T0–T3` FSM, `counter5` + `rom32x9` | Every instruction maps deterministically to cycle-by-cycle micro-operations | [`labs/lab4_cpu_v1`](labs/lab4_cpu_v1) |
| **Lab 5 → V2** | `R7` as PC (`pc_count`), synchronous `ram128x9`, `ld`/`st`/`mvnz`, 2-FF `sync2`, `LEDR` | Synchronous RAM read latency forces dedicated wait cycles in the fetch FSM (`T0–T2`) | [`labs/lab5_cpu_v2`](labs/lab5_cpu_v2) |
| **Lab 6 → V3** | Combinational 9-bit FPU (`fpu9_addsub`), `AF`/`BF`/`GF` regs, 2-bit `Gout`, `addf` | Registering `BF` in `T4` breaks `IR → BusWires → fpu9_addsub → GF` (`v1.0: 58.52 MHz → v1.1: 93.23 MHz`, `+59.3%`; `~1.37×` net on `addf` despite `6→7` cycles, `~1.59×` on other ops) | [`labs/lab6_cpu_v3`](labs/lab6_cpu_v3) |

![CPU V3 Datapath](labs/lab6_cpu_v3/docs/diagram_v3_datapath.png)

## Verification Methodology & Key Results

- **Two-layer self-checking testbenches:** hand-computed directed cases paired with exhaustive sweeps (`131,072` cases on 8-bit FPU; `524,288` on 9-bit FPU) or an independent ISS checking all `512` memory words and cycle counts.
- **Mutation / fault injection:** `12/12` intentional RTL mutations caught across `6` fault classes (`opcode`, `bus`, `timing`, `memory`, `fpu`, `reset`), plus `1` equivalence check confirming `st` skipping `T5` via [`scripts/mutation_check_cpu.sh`](scripts/mutation_check_cpu.sh), alongside `4/4` mutants in [`scripts/mutation_check_lab2.sh`](scripts/mutation_check_lab2.sh).
- **X-randomization (`XRAND=1`):** `18/18` passes (`6` CPU/system TBs × `3` Verilator seeds with `+verilator+rand+reset+2`) via [`scripts/xrand_check_cpu.sh`](scripts/xrand_check_cpu.sh).
- **Lint & FPGA STA:** `0` Verilator `-Wall` warnings across all `7` labs; Quartus Prime 18.1 Cyclone V (`5CSXFC6D6F31C6`) synthesis across `15` targets + `50 MHz` STA for Lab 5–6.

| Metric | Result | Evidence |
|---|---|---|
| Full regression (`bash scripts/regress.sh`) | `21 pass, 0 fail, 0 skip` | [`STATUS.md`](STATUS.md), [`results/`](results) |
| Verilator lint (`-Wall`) | `7/7` labs PASS (`0` warnings) | [`results/labs_*__lint.log`](results) |
| FPU 8-bit / 9-bit exhaustive | `131,072` / `524,288` vectors (`0` mismatch) | `results/labs_lab3_fpu8__tb_fpu8.log`, `results/labs_lab6_cpu_v3__tb_fpu9.log` |
| CPU V2 (`top_sys`, `5CSXFC6D6F31C6`) | `135` reg, `1,152` mem bits, `Fmax = 119.69 MHz` (setup `+11.645 ns`, hold `+0.155 ns`) | [`results/quartus/README.md`](results/quartus/README.md) |
| CPU V3 (`top_sys`, `5CSXFC6D6F31C6`) | `163` reg, `1,152` mem bits, `Fmax` `v1.0: 58.52 MHz → v1.1: 93.23 MHz` (setup `+9.274 ns`, hold `+0.183 ns`) | [`results/quartus/lab6_top_sys__critical_path.txt`](results/quartus/lab6_top_sys__critical_path.txt) |

## Repository Layout & How to Run

```text
common/      shared assertions (check.svh), ISA/FPU reference headers, CPU harness
labs/        lab0_smoke .. lab6_cpu_v3 (rtl/, tb/, docs/, mem/, README.md)
constraints/ Quartus timing constraints (top_sys_50mhz.sdc, shared by Lab 5 and Lab 6)
docs/        toolchain notes (TOOLCHAIN.md) and TikZ diagram sources (diagrams_src/)
results/     committed simulation logs, mutation logs, and Quartus .map/.sta reports
notes/       debug bug log (notes/bugs.md)
scripts/     regress.sh, mutation_check_*.sh, make_waves.sh, asm9.py, quartus_map_all.ps1
```

```bash
make sim D=labs/lab5_cpu_v2 T=tb_v2_proc          # run one testbench (add WAVE=1 for VCD)
make regress                                       # run all 21 simulations + 7 lints -> results/
make sim D=labs/lab4_cpu_v1 T=tb_e1_proc XRAND=1 SEED=1   # randomized X-init (+verilator+rand+reset+2)
bash scripts/xrand_check_cpu.sh                            # 18-run X-randomization suite -> results/
bash scripts/mutation_check_cpu.sh                         # fault-injection check (6 fault classes)
```

## Conventions & Limits

- **Conventions:** `rst_n` in repository modules; Lab 2 keeps `resetn` and Lab 4–6 keep `Resetn` to match course handout port names.
- **Limits:** Functional simulation (Verilator 5.020) and Cyclone V FPGA A&S/STA (Quartus 18.1) only; no physical DE10-Standard board run and no Quartus GUI RTL Viewer captures. After registering `BF` (`v1.1`), V3 `Fmax` reaches `93.23 MHz` (still below `100 MHz`) because the critical path now lies inside combinational `fpu9_addsub` (`u_bf → u_fpu → u_gf`). P1 serves as the RTL and verification foundation before multi-clock protocols, CDC, and FIFOs (planned in P2–P4).
- **Next steps (if extended):** Pipeline the 9-bit FPU itself (between align/add and normalize) to push V3 `Fmax` above 100 MHz, complete pin assignments for DE10-Standard board bring-up, and add the standalone FSM mini-system (Gate G2).
- **AI Assistance:** Initial testbenches, reference verification harnesses/models, automation scripts, and starter templates/diagrams were AI-assisted; RTL design (Lab 2–3; Labs 0–1, 4–6 completed from starter skeletons), micro-op tables, design assumptions, simulations, and STA analysis are my own work re-run end-to-end.

## Sources

- F. Vahid, *Digital Design* (chapters 3–5): FSM, datapath components, RTL design.
- Course Pre-Labs and Labs 1–6 (HCMUT); handouts are not redistributed here. Parts derived from lab templates are marked in each lab's README.
- Labs 4–6 follow the course adaptation of the Intel FPGA University Program processor exercises (simple processor → enhanced processor). Code given in the handouts (`regn`, `dec3to8`, the ROM template) is marked as such in the source comments; everything else was written for this repository.
