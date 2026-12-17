# Lab 5: CPU V2 (`PC`, `ld`, `st`, `mvnz`) + RAM + LED

Upgrades V1 into a CPU with a unified memory: `R7` acts as the `PC`, a synchronous `128×9` RAM is read and written, `Run` is synchronized through `sync2`, and results are shown on `LEDR`.

## Design

- **CPU V2 (`rtl/proc.sv`, `rtl/pc_count.sv`, `rtl/addsub9.sv`):** adds `ADDR`, `DOUT`, the `W` flip-flop, and a `T1` step that waits for the registered RAM to latch the fetch address; **System (`rtl/top_sys.sv`, `rtl/ram128x9.sv`, `rtl/sync2.sv`):** address decode `A8A7 = 00` (RAM) / `01` (`LEDR`).
- Diagrams & micro-ops: [diagram_v2_datapath.png](docs/diagram_v2_datapath.png), [diagram_v2_fsm.png](docs/diagram_v2_fsm.png), [diagram_v2_system.png](docs/diagram_v2_system.png), [microops_v2.md](docs/microops_v2.md).
- **Takeaway:** the 1-cycle latency of a registered RAM forces the fetch to take 3 steps (`T0..T2`); `W` must be a flip-flop so that glitches cannot write the RAM by mistake, and `sync2` protects `Run` against metastability.

## Verification

| TB | What it checks | Log |
|---|---|---|
| `tb_v2_proc` | V2-T01..T09 suite + boundary addresses `000`/`1FE` + opcode `111` (NOP, label `op111`) + `rst`/`idle` + cross-run of `prog_e2.hex`; every program is checked against an **ISS over all 512 words + cycle counts** (`LAT_FETCH=3`, `LAT_SHORT=1`, `LAT_LONG=3`) | `results/labs_lab5_cpu_v2__tb_v2_proc.log` |
| `tb_v2_system` | `top_sys` running `mem/led_count.hex` (`LEDR` `0..6`, `Run=0` holds `LEDR`, white-box check of RAM word `07F`) | `results/labs_lab5_cpu_v2__tb_v2_system.log` |

Additionally: `XRAND=1` (`+verilator+rand+reset+2`, seeds `1..3`) for both `tb_v2_proc` & `tb_v2_system` (`6/6` PASS, [xrand log](../../results/labs_cpu__xrand_check.log)); `6/6` intentional Lab 5 bugs caught + `1` equivalence check A7 (`st` without `T5`) as expected ([mutation log](../../results/labs_cpu__mutation_check.log)).

## Results

- **Sim & lint:** `2/2` TBs PASS; `make lint` `0` warnings; waveforms [wave_v2_proc.png](docs/wave_v2_proc.png), [wave_v2_system.png](docs/wave_v2_system.png).
- **Quartus STA (`5CSXFC6D6F31C6`, `CLOCK_50 = 20 ns`):** **`Fmax = 119.69 MHz`** (Slow 85C), worst setup **`+11.645 ns`** (Slow 85C), worst hold **`+0.155 ns`** (Fast 0C); `135` reg (`Tstep_Q` one-hot, `6` FFs), `1,152` memory bits, `12` pins ([lab5 sta.summary](../../results/quartus/lab5_top_sys__top_sys_v2.sta.summary)).

## Assumptions & limits

- Details A1–A7 (the deliberate deviation of using `ram128x9` instead of the IP Catalog, the proof that `st` still writes correctly without `T5` and why `T5` is kept, `mvnz` before `add/sub`, the white-box `dut.u_ram.mem` check) are in [docs/notes_and_assumptions.md](docs/notes_and_assumptions.md).
- [`constraints/top_sys_50mhz.sdc`](../../constraints/top_sys_50mhz.sdc) only constrains `CLOCK_50` (the `2` inputs `Resetn`/`Run` and `9` outputs `LEDR` are unconstrained); no pin assignments, no RTL Viewer capture, no board run.

AI assistance: initial RTL skeleton (`proc`, `ram128x9`) and the timing constraint file, testbench and test infrastructure (first version), automation scripts, diagrams. Completing the RTL, the micro-op table, the design decisions and the interpretation of results are mine; I re-ran every result myself.
