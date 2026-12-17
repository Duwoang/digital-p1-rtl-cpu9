# Lab 0: Smoke test `counter4` (Gate G0)

Quick check of the toolchain (Verilator 5.020, `make`, `common/check.svh`, `scripts/regress.sh`) before the datapath/CPU labs.

## Design

- `rtl/counter4.sv`: 4-bit counter register (`clk`, synchronous active-low `rst_n` with priority over `en`, `en = 1` increments `q + 1`, wraps `F → 0`).
- **Takeaway:** use `always_ff` with `<=` for registers; Verilator initializes FFs to `0`, so a reset check at `t=0` only means something when paired with a reset asserted in the middle of counting (`T05b`).

## Verification & results

| Item | Command / testbench | Result | Evidence |
|---|---|---|---|
| Simulation `tb_counter4` (T01–T05) | `make sim D=labs/lab0_smoke T=tb_counter4` | PASS (`5/5` checks) | `results/labs_lab0_smoke__tb_counter4.log` |
| Lint `-Wall` | `make lint D=labs/lab0_smoke` | PASS (`0` warnings) | `results/labs_lab0_smoke__lint.log` |

## Assumptions & limits

- Synchronous active-low reset (`rst_n`); no carry flag; functional simulation only (no board run, no `SIM=questa` run).

AI assistance: testbench and test infrastructure (first version), automation scripts. The RTL follows a reference template that I read, understood and verified; I re-ran every result myself.
