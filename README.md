# P1 — Digital RTL Fundamentals & 9-bit Processor

A progressive SystemVerilog hardware project moving from combinational arithmetic and FSM design (Labs 1–3) to a 9-bit multi-cycle processor built across three regression-verified versions (**V1 shared bus → V2 PC + RAM → V3 FPU integration**).
My goal was to practice cycle-accurate RTL design and structured verification where every upgrade keeps previous test suites passing and every `PASS` claim is backed by committed logs.

> **Status:** Labs 0–3 are published with logs. Labs 4–6 (CPU V1–V3) are published one lab per commit (tags `v1`, `v2`, `v3`); see [`STATUS.md`](STATUS.md). Nothing is marked PASS without a log in `results/`.

## Roadmap

| Step | What is added | Core engineering takeaway | Status |
|---|---|---|---|
| **Lab 0** | Smoke test `counter4`, `make` flow, `check.svh`, `regress.sh` | Toolchain proven before real design work | PASS ([`labs/lab0_smoke`](labs/lab0_smoke)) |
| **Lab 1** | 8-bit datapaths: `adder_n`, `mult8`, `accum8`, `reg_mult8`, `alu8` | Unsigned carry vs signed overflow; synchronous vs asynchronous reset | PASS ([`labs/lab1_accum_mult`](labs/lab1_accum_mult)) |
| **Lab 2** | 9-state FSM (one-hot, modified one-hot, binary), shift-register detector, Morse encoder | `User-Encoded` (`4` reg, `5` ALUT) vs `One-Hot` (`8` reg, `12` ALUT) on Cyclone V | PASS ([`labs/lab2_fsm_morse`](labs/lab2_fsm_morse)) |
| **Lab 3** | Combinational 8-bit floating-point adder/subtractor (`fpu8_addsub`) | Bit-level policies (guard, truncation, underflow flush, overflow) must be locked before writing RTL | PASS ([`labs/lab3_fpu8`](labs/lab3_fpu8)) |
| **Lab 4 → V1** | 9-bit shared-bus CPU, `T0–T3` control FSM, `mv`/`mvi`/`add`/`sub` | Every instruction maps to cycle-by-cycle micro-operations | in progress |
| **Lab 5 → V2** | `R7` as PC, synchronous RAM, `ld`/`st`/`mvnz`, LED output | Synchronous RAM latency sets the number of fetch steps | in progress |
| **Lab 6 → V3** | 9-bit FPU and `addf` instruction | Cost of a long combinational unit on `Fmax` | in progress |

## Verification & Results (Labs 0–3)

- **Self-checking testbenches:** every testbench prints `PASS <name>` / `FAIL <name> exp=.. got=..` and ends with `ALL PASS`; hand-computed cases are combined with exhaustive or random sweeps.
- **Exhaustive FPU check:** `131,072` vectors (`256 × 256 × 2`) of the 8-bit FPU against an integer reference model, `0` mismatch.
- **Mutation check:** `4/4` intentional FSM bugs caught by [`scripts/mutation_check_lab2.sh`](scripts/mutation_check_lab2.sh).
- **Lint & FPGA synthesis:** `0` Verilator `-Wall` warnings on Labs 0–3; Quartus Prime 18.1 Analysis & Synthesis on Cyclone V `5CSXFC6D6F31C6` for `10` targets, `0` errors.

| Metric | Result | Evidence |
|---|---|---|
| Regression (`make regress`) | `14` testbenches PASS, lint `4/4` | [`results/`](results) |
| Lab 2 FSM (3 encodings + shift register) | `20,000` random cycles each, identical `z` | `results/labs_lab2_fsm_morse__tb_*.log` |
| Lab 3 FPU 8-bit | `ok=97192 zero=512 ov=30720 uf=2648 mismatch=0` | `results/labs_lab3_fpu8__tb_fpu8.log` |
| Quartus A&S (Labs 1–3) | register / ALUT counts per design | [`results/quartus/README.md`](results/quartus/README.md) |

## Repository Layout & How to Run

```text
common/      shared assertions (check.svh) and shared FSM testbench body
labs/        one folder per lab: rtl/ tb/ docs/ README.md
docs/        toolchain notes (TOOLCHAIN.md) and TikZ diagram sources (diagrams_src/)
results/     committed simulation, lint and mutation logs; Quartus reports in results/quartus/
notes/       bug log (notes/bugs.md)
scripts/     regress.sh, mutation_check_lab2.sh, make_waves.sh, vcd2png.py, quartus_map_all.ps1
```

```bash
make sim D=labs/lab3_fpu8 T=tb_fpu8        # run one testbench (add WAVE=1 for VCD)
make regress                               # all testbenches + lint -> results/
bash scripts/mutation_check_lab2.sh        # FSM mutation check
```

## Conventions & Limits

- **Conventions:** `rst_n` in repository modules; Lab 2 keeps `resetn` and Labs 4–6 keep `Resetn` to match course handout port names. RTL in `rtl/` is synthesizable; delays, randomness and file I/O stay in `tb/`.
- **Limits:** functional simulation (Verilator 5.020) and Quartus Analysis & Synthesis only; no physical DE10-Standard board run and no RTL Viewer captures. Course handouts are not included in this repository (see Sources).
- **AI assistance:** initial testbenches and verification infrastructure, automation scripts and diagrams were AI-assisted. Labs 0–1 RTL was adapted from starter templates, then studied and verified by me; Labs 2–3 RTL, design decisions and result analysis are my own. Every result was re-run by me.

## Sources

- F. Vahid, *Digital Design* (chapters 3–5): FSM, datapath components, RTL design.
- Course Pre-Labs and Labs 1–6 (HCMUT); handouts are not redistributed here. Parts derived from lab templates are marked in each lab's README.
