# STATUS — P1 Digital RTL Fundamentals & 9-bit Processor

**Rule:** an item is marked `PASS` only when the matching log exists in `results/` (Evidence column).
States: `PLANNED` → `IN PROGRESS` → `PASS` | `OPEN` (attempted but not passing; reason recorded).
Last updated: 2026-12-17

## Gates (P1 plan, section 4.9)

| Gate | Scope | Status | Evidence |
|---|---|---|---|
| G0 | Scope + toolchain: simulator runs, lab handouts inventoried | PASS (toolchain) | results/labs_lab0_smoke__tb_counter4.log |
| G1 | FSM / datapath: Labs 1–2 | PASS (sim) | results/labs_lab1_accum_mult__tb_*.log; results/labs_lab2_fsm_morse__tb_*.log; results/labs_lab2_fsm_morse__mutation_check.log |
| G2 | RTL methodology: Soda/Laser mini-system | PLANNED (later, outside Labs 0–6) | — |
| G3 | CPU V1 (Lab 4): V1-T01..T08 | PASS (sim + Quartus A&S) | results/labs_lab4_cpu_v1__tb_e1_proc.log, results/labs_lab4_cpu_v1__tb_e2_system.log, results/quartus/lab4_* |
| G4 | CPU V2 (Lab 5): V2-T01..T09 | PASS (sim + STA 50 MHz) | results/labs_lab5_cpu_v2__tb_v2_*.log, results/labs_cpu__mutation_check.log, results/quartus/lab5_top_sys__top_sys_v2.sta.summary |
| G5 | FPU 8-bit / 9-bit (Lab 3 & Lab 6): V3 unit tests | PASS (sim, 8-bit & 9-bit) | results/labs_lab3_fpu8__tb_fpu8.log, results/labs_lab6_cpu_v3__tb_fpu9.log |
| G6 | `addf` integration (Lab 6) + V1–V3 regression | PASS (sim + STA 50 MHz) | results/labs_lab6_cpu_v3__tb_v3_*.log, results/labs_cpu__xrand_check.log, results/quartus/lab6_top_sys__top_sys_v3.sta.summary |

## Lab ledger

| Lab | Folder | Status | Evidence | Notes |
|---|---|---|---|---|
| Lab 1 accumulator + multiplier | labs/lab1_accum_mult | PASS (sim) | results/labs_lab1_accum_mult__tb_*.log; results/quartus/lab1_* | Quartus A&S (`5CSXFC6D6F31C6`): PASS. RTL Viewer: NOT RUN. Board: NOT RUN (no kit). Assumptions: see the lab README |
| Lab 2 FSM / Morse | labs/lab2_fsm_morse | PASS (sim) | results/labs_lab2_fsm_morse__tb_e1_fsm.log, results/labs_lab2_fsm_morse__tb_e1_fsm0.log, results/labs_lab2_fsm_morse__tb_e2_fsm_bin.log, results/labs_lab2_fsm_morse__tb_e3_sr.log, results/labs_lab2_fsm_morse__tb_e4_morse.log, results/labs_lab2_fsm_morse__mutation_check.log; results/quartus/lab2_* | Exp 1–4 PASS in simulation with waveforms; lint 0 warnings; Exp 1–4 mutations caught. Quartus A&S (`5CSXFC6D6F31C6`): PASS, including the Exp 2 State Machines report. RTL Viewer: NOT RUN. Board: NOT RUN (no kit) |
| Lab 3 FPU 8-bit | labs/lab3_fpu8 | PASS (sim) | results/labs_lab3_fpu8__tb_fpu8.log; results/quartus/lab3_* | T01–T08 + exhaustive 131,072 input combinations (0 mismatches); lint 0 warnings; waveform + mutation check. Quartus A&S (`5CSXFC6D6F31C6`): PASS (0 registers). RTL Viewer: NOT RUN. Board: NOT RUN (no kit) |
| Lab 4 → CPU V1 | labs/lab4_cpu_v1 | PASS (sim + Quartus A&S) | results/labs_lab4_cpu_v1__tb_e1_proc.log, results/labs_lab4_cpu_v1__tb_e2_system.log, results/labs_lab4_cpu_v1__lint.log, results/labs_cpu__xrand_check.log, results/labs_cpu__mutation_check.log; results/quartus/lab4_* | V1-T01..T08 + unused opcode (`100`) + ROM/counter system PASS; `XRAND=1` 6/6 runs (`tb_e1_proc`, `tb_e2_system`); lint 0 warnings; 3/3 mutations caught; 3 diagrams + 2 waveforms. Quartus A&S (`5CSXFC6D6F31C6`): PASS (`proc` 103 reg, `top_e2` 113 reg). RTL Viewer / Board: NOT RUN |
| Lab 5 → CPU V2 | labs/lab5_cpu_v2 | PASS (sim + STA 50 MHz) | results/labs_lab5_cpu_v2__tb_v2_proc.log, results/labs_lab5_cpu_v2__tb_v2_system.log, results/labs_lab5_cpu_v2__lint.log, results/labs_cpu__xrand_check.log, results/labs_cpu__mutation_check.log; results/quartus/lab5_top_sys* | V2-T01..T09 + ISS check of all 512 words and cycle counts (`LAT_*`) + reset cycle match + boundary words `000/1FE/07F` + cross-run of `prog_e2` + `led_count` PASS; `XRAND=1` 6/6 runs (`tb_v2_proc`, `tb_v2_system`); lint 0 warnings; 6/6 intentional faults caught + 1 equivalence check A7 (`st` without `T5`) as expected; 3 diagrams + 2 waveforms. Quartus A&S + STA (`5CSXFC6D6F31C6`, `constraints/top_sys_50mhz.sdc`): PASS (`Fmax = 119.69 MHz`, setup `+11.645 ns` Slow 85C, hold `+0.155 ns` Fast 0C; 135 reg, 1,152 block memory bits). RTL Viewer / Board: NOT RUN |
| Lab 6 → CPU V3 | labs/lab6_cpu_v3 | PASS (sim + STA 50 MHz) | results/labs_lab6_cpu_v3__tb_fpu9.log, results/labs_lab6_cpu_v3__tb_v3_proc.log, results/labs_lab6_cpu_v3__tb_v3_system.log, results/labs_lab6_cpu_v3__lint.log, results/labs_cpu__xrand_check.log, results/labs_cpu__mutation_check.log; results/quartus/lab6_* | FPU 9-bit exhaustive 524,288 combinations (`0 mismatch`) + V2 suite + `addf` (including overflow `0EF+0EF -> 000`) + ISS 512 words + `AddSubF` + `addf_demo` PASS; `XRAND=1` 6/6 runs (`tb_v3_proc`, `tb_v3_system`); lint 0 warnings; 3/3 lab-specific mutations caught; diagrams + waveforms. Quartus A&S + STA (`5CSXFC6D6F31C6`, `constraints/top_sys_50mhz.sdc`): PASS (`Fmax` `v1.0: 58.52 MHz → v1.1: 93.23 MHz`, setup `+9.274 ns` Slow 85C, hold `+0.183 ns` Fast 0C; 163 reg). RTL Viewer / Board: NOT RUN |

Note: the CPU grows step by step in `labs/lab4_cpu_v1`, `labs/lab5_cpu_v2`, `labs/lab6_cpu_v3`, so V1, V2 and V3 all run independently in `scripts/regress.sh` (release milestones use git tags).
