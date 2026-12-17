# Lab 4: CPU V1 (`mv`, `mvi`, `add`, `sub`) + ROM

The start of the 9-bit CPU: a shared bus, registers `R0–R7` and a `T0–T3` FSM that turns each instruction into a cycle-by-cycle sequence of micro-operations.

## Design

- **Exp 1 (`rtl/proc.sv`, `rtl/addsub9.sv`, `rtl/regn.sv`, `rtl/dec3to8.sv`):** bus mux selects `DIN` / `G` / `R0–R7`; **Exp 2 (`rtl/top_e2.sv`, `rtl/counter5.sv`, `rtl/rom32x9.sv`):** two clocks, `MClock` (ROM) and `PClock` (CPU).
- Diagrams & micro-ops: [diagram_v1_datapath.png](docs/diagram_v1_datapath.png), [diagram_v1_fsm.png](docs/diagram_v1_fsm.png), [diagram_v1_system.png](docs/diagram_v1_system.png), [microops_v1.md](docs/microops_v1.md).
- **Takeaway:** assign defaults to every control signal (`Rin`, `Rout`, `Gin`, `Done`) at the top of `always_comb` to avoid latches; use `[7:0]` vectors and a `for` initialization loop that both Verilator and Quartus 18.1 accept.

## Verification

| TB | What it checks | Log |
|---|---|---|
| `tb_e1_proc` | V1-T01..T08, Figure 2, `Done` cycle counts, read-back of `R0–R7` via `mv Rk,Rk`, opcode `100` (NOP) | `results/labs_lab4_cpu_v1__tb_e1_proc.log` |
| `tb_e2_system` | `counter5` + `rom32x9` running `mem/prog_e2.hex` (18 instructions), compared with a model that reads the same `.hex` | `results/labs_lab4_cpu_v1__tb_e2_system.log` |

Additionally: `XRAND=1` (`+verilator+rand+reset+2`, seeds `1..3`) on `tb_e1_proc` & `tb_e2_system` (`6/6` PASS, [xrand log](../../results/labs_cpu__xrand_check.log)); all `3/3` intentional bugs (`sub AddSub=0`, `DINout` disabled, `Done` in `T2`) are caught ([mutation log](../../results/labs_cpu__mutation_check.log)).

## Results

- **Sim & lint:** `tb_e1_proc` & `tb_e2_system` PASS; `make lint D=labs/lab4_cpu_v1` `0` warnings; waveforms [wave_v1_proc.png](docs/wave_v1_proc.png), [wave_v1_system.png](docs/wave_v1_system.png).
- **Quartus (`5CSXFC6D6F31C6`):** `proc` `103` reg / `22` pins (`Tstep_Q` one-hot, `4` FFs); `top_e2` `113` reg / `14` pins ([results/quartus/README.md](../../results/quartus/README.md)).

## Assumptions & limits

- Details A1–A7 (opcodes `100..111` are NOP + `Done`, async `Resetn` exception, waveforms & register counts) are in [docs/notes_and_assumptions.md](docs/notes_and_assumptions.md).
- Verilator simulation and Quartus A&S only (no STA, because `MClock`/`PClock` are push-button clocks; data registers have no reset; no RTL Viewer capture / board run).

AI assistance: initial RTL skeleton, testbench and test infrastructure (first version), `mem/prog_e2.asm`, automation scripts, diagrams. Completing the RTL, the micro-op table, the design decisions and the interpretation of results are mine; I re-ran every result myself.
