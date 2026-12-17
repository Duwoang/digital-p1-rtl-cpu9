# Lab 6: CPU V3, 9-bit FPU Integration & the `addf` Instruction

Integrates `fpu9_addsub` (`1.F × 2^(E−7)`) into CPU V2 through opcode `111` (`addf`), and measures the speed cost (`Fmax` drops because the critical path runs through the combinational FPU).

## Design

- **9-bit FPU (`rtl/fpu9_*.sv`):** purely combinational, `0` registers; **CPU V3 (`rtl/proc.sv`):** adds the `AF`/`GF` registers, `AddSubF = 0` from the FSM, and `Gout[1:0]` (`10=G`, `01=GF`).
- Diagrams & micro-ops: [diagram_fpu9.png](docs/diagram_fpu9.png), [diagram_v3_datapath.png](docs/diagram_v3_datapath.png), [diagram_v3_fsm.png](docs/diagram_v3_fsm.png), [diagram_v3_system.png](docs/diagram_v3_system.png), [microops_v3.md](docs/microops_v3.md).
- **Takeaway:** adding a combinational arithmetic block to a single execute cycle (`T4`) stretches the critical path through `IR → Rout → BusWires → fpu9_addsub → GF`; to raise `Fmax`, the FPU could be pipelined (between align and normalize) or both operands could be registered before the FPU so the critical path no longer goes through the bus.

## Verification

| TB | What it checks | Log |
|---|---|---|
| `tb_fpu9` | `8` hand-computed vectors + exhaustive `524,288` combinations against `common/fpu9_model.svh` | `results/labs_lab6_cpu_v3__tb_fpu9.log` |
| `tb_v3_proc` | The full V2 suite (regression) + `addf` (overflow `0EF+0EF -> 000`, random cases, `add` & `mvnz` after `addf`) + **ISS over 512 words & cycle counts** | `results/labs_lab6_cpu_v3__tb_v3_proc.log` |
| `tb_v3_system` | `top_sys` running `mem/addf_demo.hex`: `LEDR = 07C, 084, 08A, 090, 093, 096` (`1.75 → 5.5`) | `results/labs_lab6_cpu_v3__tb_v3_system.log` |

Additionally: `XRAND=1` (`+verilator+rand+reset+2`, seeds `1..3`) for `tb_v3_proc` & `tb_v3_system` (`6/6` PASS, [xrand log](../../results/labs_cpu__xrand_check.log)); all `3/3` Lab 6 mutants caught ([mutation log](../../results/labs_cpu__mutation_check.log)).

## Results

- **Sim & lint:** `tb_fpu9` (`ok=457128 zero=1024 ov=63488 uf=2648 mismatch=0`), `tb_v3_proc`, `tb_v3_system` PASS; `make lint` `0` warnings; waveforms [wave_fpu9.png](docs/wave_fpu9.png), [wave_v3_system.png](docs/wave_v3_system.png).
- **Quartus STA (`5CSXFC6D6F31C6`, `CLOCK_50 = 20 ns`):** **`Fmax = 58.52 MHz`** (Slow 85C), worst setup **`+2.913 ns`** (Slow 85C, delay `16.823 ns`), worst hold **`+0.171 ns`** (Fast 0C); `153` reg, `1,152` memory bits, `12` pins ([critical_path.txt](../../results/quartus/lab6_top_sys__critical_path.txt)).

## Assumptions & limits

- Bit-level policies (`GUARD=0`, `E_MAX=14`, overflow writes `9'h000`, `mvnz` only tests `G`), hand-computed vectors and the critical-path analysis are in [docs/notes_and_assumptions.md](docs/notes_and_assumptions.md).
- Not IEEE 754; [`constraints/top_sys_50mhz.sdc`](../../constraints/top_sys_50mhz.sdc) (shared with Lab 5) does not constrain `Resetn`/`Run`/`LEDR`; no RTL Viewer capture, no board run.

AI assistance: initial RTL skeleton (`proc`, `ram128x9`) and the timing constraint file, testbench and test infrastructure (first version), automation scripts, diagrams. Completing the RTL (9-bit FPU, CPU V3), the micro-op table, the design decisions and the interpretation of results are mine; I re-ran every result myself.
