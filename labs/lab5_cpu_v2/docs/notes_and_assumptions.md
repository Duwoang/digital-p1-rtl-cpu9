# Lab 5: TB programs, waveforms & ASSUMPTIONS

## Programs in `tb_v2_proc`

| Program | Content | Key checks |
|---|---|---|
| `v1_regress` | `mvi/mv/add/sub` from memory, 9-bit overflow, `mv R5,R7` | `5, 1FE, 8, 0, 1`, address of the instruction after `mv R5,R7` |
| `ldst` | `st` followed by `ld`, `Rx = Ry`, preloaded word `050` | `0AB, 155, 0F0` |
| `mvnz` | The 5-iteration loop from Pre-Lab 5; `mvnz` not taken and taken | `5, 077, 001` |
| `jump` | `mvi R7,#L`, `mv R7,R2` jump over a trap instruction | `011, 022, 033` |
| `boundary` | `ld` at `000`, `st/ld` at `1FE`, opcode `111` (NOP) | Matches `mem[0]`, `15A`, `R4` unchanged after opcode `111` |
| `rst`, `idle` | Reset in the middle of a program; `Run = 0` for 30 cycles | `rst` matches the clean run's cycle count exactly (`139`); `idle` writes nothing and keeps `ADDR` |
| `cross_v1` | Cross-run of `labs/lab4_cpu_v1/mem/prog_e2.hex`: check `V2_cross_patch_is_mvi_R7`, then patch `mem[10..11]` (`mvi R7,#0x0FF`) into `mv R0,R0`, followed by `st` of `R0..R5` | `3, 100, 8, 1FA, 1FD` + all 512 words match the ISS |

White-box note for `tb_v2_system`: the `SYS_ram_07F_boundary` check reads the simulation array `dut.u_ram.mem[7'h7F]` directly; if `ram128x9` is replaced by an IP Catalog block (`altsyncram`), drop this check (or check indirectly with an `ld` output to `LEDR`).

## Waveforms & Quartus registers (`5CSXFC6D6F31C6`)

| Image | Content |
|---|---|
| `docs/wave_v2_proc.png` | V2 `proc` (0–300 ns): `Tstep_Q` (`T0..T5`), `IR[8:0]`, `ADDR`, `DIN`, `BusWires[8:0]`, `R0[8:0]`, `R7/PC[8:0]` and `W` |
| `docs/wave_v2_system.png` | V2 `top_sys` (0–4000 ns): `Run` synchronized through `run_sync`, `W` write pulses updating `LEDR` `0 → 1 → 2` |

`top_sys` V2 = `135` registers: `R0..R6` (`63`) + `R7/PC` (`9`) + `IR` (`9`) + `A` (`9`) + `G` (`9`) + `Tstep_Q` one-hot (`6`) + `ADDR` (`9`) + `DOUT` (`9`) + `W` (`1`) + `sync2` (`2`) + `LEDR` (`9`).

## ASSUMPTIONS / OPEN QUESTIONS

1. **A1 opcodes & unused opcode `111`:** `ld = 100`, `st = 101`, `mvnz = 110`; opcode `111` in V2 is a **NOP** (`T3 → T0`, no register/RAM write; checked in `prog_boundary`).
2. **A2 `proc` ports:** `DIN, Resetn, Clock, Run, DOUT, ADDR, W`.
3. **A3 `mv Rx,R7`:** returns the address of the next instruction (Pre-Lab 5).
4. **A4 RAM (deliberate deviation from the handout):** the handout asks for a `128 x 9` RAM generated with the Quartus IP Catalog, but the design uses `rtl/ram128x9.sv` to keep one RTL source for both Verilator and Quartus. Quartus infers `ram128x9` as a `1,152`-bit `altsyncram` block RAM (Warning `276021`), and its synchronous rising-edge behavior matches simulation (`q = mem[addr_q]`).
5. **A5 `led_count.asm` & pins:** `DELAY = 3` for fast simulation; a 50 MHz board needs a longer delay loop. DE10-Standard pins are not assigned.
6. **Reset, `mvnz` before `add/sub` & the `Resetn` name:** **asynchronous**, active-low reset (`Tstep_Q = T0`, `R7/PC = 0`, `W = 0`); `R0–R6`, `A`, `G`, `IR`, `ADDR`, `DOUT` are not reset, so running `mvnz` before any `add`/`sub` gives an undefined result. The name `Resetn` follows the handout.
7. **V2 per-instruction latency** (parameters in `common/cpu9_tb_harness.svh`: `LAT_FETCH = 3`, `LAT_SHORT = 1`, `LAT_LONG = 3`):
   - `mv`, `mvnz`, opcode `111` (NOP): `LAT_FETCH + LAT_SHORT` = **4 cycles** (`T0..T3`).
   - `mvi`, `add`, `sub`, `ld`, `st`: `LAT_FETCH + LAT_LONG` = **6 cycles** (`T0..T5`).
   - **Why `T5` is kept for `st` (not because of a write bug):** in `T4` the FSM asserts `DOUTin = 1` and `W_D = 1`; the rising edge ending `T4` latches `DOUT = Rx` and `W = 1` while `ADDR` holds `Ry`. If `st` skipped `T5` and went straight `T4 → T0`, then in `T0` the FSM would combinationally assert `ADDRin = 1`, `Rout = R7`, `W_D = 0`; at the **rising edge ending `T0`**, every flip-flop samples the values from before the edge, so the synchronous RAM still latches the **old `ADDR` (`Ry`)**, `DOUT` (`Rx`) and `W = 1` and writes `mem[Ry]` correctly, at the same edge where the `ADDR` register loads the `PC` for the next cycle. This is verified by the `EQUIV_CHECK` entry in `results/labs_cpu__mutation_check.log` produced by `scripts/mutation_check_cpu.sh`: the case `L5 st without T5 (T4->T0)` only fails the 8 `*_iss_cycles` lines, while all 512 ISS words and `tb_v2_system` still PASS. Keeping `T5` is a **design choice** so that every long instruction uses 3 execute steps (`T3..T5`), which keeps the FSM regular and makes adding `addf` easy; for speed, `st` alone could be reduced to 5 cycles.
