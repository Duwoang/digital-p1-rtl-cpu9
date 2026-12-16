# P1 — Digital RTL Fundamentals & 9-bit Processor

Educational project: FSM, datapath and a 9-bit processor in SystemVerilog, developed in three versions
(V1 Simple → V2 Enhanced → V3 FPU integration). Based on university course labs; the course handouts and
lecture slides are **not** included in this repository.

> **Status: in progress.** See [STATUS.md](STATUS.md). Nothing is marked PASS without a log in `results/`.

## Mapping labs → versions

| Lab | Content | Where |
|---|---|---|
| Lab 1 | Accumulator, multiplier | `labs/` |
| Lab 2 | FSM, Morse code | `labs/` |
| Lab 3 | Floating-point adder (8-bit) | `labs/` |
| Lab 4 | Simple processor | `cpu/` — tag `v1` |
| Lab 5 | Enhanced processor (PC, memory) | `cpu/` — tag `v2` |
| Lab 6 | 9-bit FPU integration (`addf`) | `cpu/` — tag `v3` |

## Layout

```
common/      shared testbench macros (check.svh)
labs/        one folder per lab/mini-project: rtl/ tb/ README.md
cpu/         single evolving CPU (rtl/ tb/), snapshots by git tag
docs/        ISA, micro-operations, diagrams
results/     simulation logs used as evidence
notes/       bug log
scripts/     regress.sh (sim + lint), make_waves.sh / vcd2png.py, quartus_map_all.ps1, ...
```

## How to run

Requires `make` and Verilator 5. `SIM=questa` (ModelSim/Questa) is wired in the Makefile but untested.

```
make sim D=labs/lab0_smoke T=tb_counter4     # one testbench
make regress                                 # all testbenches + lint of every lab, logs -> results/
```

Every testbench prints `PASS <name>` / `FAIL <name>` lines and ends with `ALL PASS` or a fatal error.

## Conventions

- Reset signal: `rst_n` in code written for this repo. Lab 2 keeps `resetn` (the handout's name; it also appears in the saved waveforms).
- Each lab's `README.md` states what is PASS (with a log in `results/`), what is NOT RUN, and which parts were AI-assisted.
- A lab whose RTL is still unfinished carries a `.wip` file; `make regress` skips it, so the rest stays all-PASS.

## Scope and limits

Functional simulation only unless stated otherwise. No pipeline/cache. FPGA timing is limited to what the labs ask;
ASIC synthesis/STA is out of scope here.

## Sources

Vahid, *Digital Design* (chapters 3–5); course Pre-Labs/Labs 1–6 (not redistributed).
Parts derived from lab templates are marked in each lab's README.
