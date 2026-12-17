# Constraints

| File | Used by | Content |
|---|---|---|
| `top_sys_50mhz.sdc` | Lab 5 `top_sys` (CPU V2), Lab 6 `top_sys` (CPU V3) | `CLOCK_50` at 20 ns (50 MHz) + `derive_clock_uncertainty` |

- Only timing constraints are provided. There are **no pin assignments**: the designs were not run on a DE10-Standard board, so no `.qsf` pin locations are committed.
- I/O ports (`Resetn`, `Run`, `LEDR[8:0]`) have no input/output delay, so Quartus reports them as unconstrained; the `Fmax` and slack in `results/quartus/` are register-to-register.
- The Quartus reports in `results/quartus/` were generated with these same constraints, before the file was moved here from `labs/lab5_cpu_v2/quartus/top_sys.sdc` (only comments changed).
- Lab 1–4 targets are synthesis-only (Analysis & Synthesis) and use no SDC.
