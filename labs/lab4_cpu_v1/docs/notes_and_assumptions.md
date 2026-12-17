# Lab 4: Waveform notes, Quartus register counts & ASSUMPTIONS

## Waveforms

| Image | Content |
|---|---|
| `docs/wave_v1_proc.png` | Exp 1 `proc` (0–220 ns): the Figure 2 sequence (`mvi R0,#5` → `mv R1,R0` → `add R0,R1` → `sub R0,R0`), showing `Tstep_Q` (`T0..T3`), `BusWires` (`005`, `00A`, `000`) and the `Done` pulses |
| `docs/wave_v1_system.png` | Exp 2 `top_e2` (0–250 ns): the two clocks `MClock` and `PClock`, `counter5` incrementing `addr`, `rom_data` driving instruction words, and `Done` asserting at the end of each instruction |

## Quartus register count (`5CSXFC6D6F31C6`)

- `proc` (`103` reg) = `R0..R7` (`8 × 9 = 72`) + `IR` (`9`) + `A` (`9`) + `G` (`9`) + FSM `Tstep_Q` re-encoded one-hot (`4`).
- `top_e2` (`113` reg) = `proc` (`103`) + `counter5` (`5`) + `rom32x9 addr_q` (`5`).

## ASSUMPTIONS / OPEN QUESTIONS

1. **A1 handout skeleton:** fixed the port-list syntax using `;`, `always_comb @(...)`, and duplicate `reg` declarations. `IR` is `[8:0]`, so the opcode is `IR[8:6]`, `X = IR[5:3]`, `Y = IR[2:0]`.
2. **A2 `dec3to8`:** changed the `[0:7]` vector to `[7:0]` (avoids Verilator's `ASCRANGE` warning) while keeping the mapping `Y[i] = Ri`.
3. **A3 Exp 2 (TB):** `counter5` resets to `0`; each rising edge of `MClock` both latches `addr_q` and increments `Q`, so after *k* `MClock` pulses `DIN = rom[k-1]`.
4. **A4 ROM:** Pre-Lab 4 mentions both "32 four-bit words" and "32 x 9"; `32 x 9` is used, following Lab 4 Figure 4.
5. **A5 Unused opcodes (`100..111`):** treated as **NOP that asserts `Done = 1` in `T1`** (no `Rin`/`Ain`/`Gin`) and returns to `T0`, so external logic waiting for `Done` never hangs. Checked in `tb_e1_proc`.
6. **A6 Reset & the `Resetn` name:** `Tstep_Q` has an **asynchronous**, active-low reset (`negedge Resetn`, back to `T0`); `R0–R7`, `A`, `G`, `IR` are not reset. The name `Resetn` follows the handout port name (an exception to `rst_n`).
7. **A7 `Done`:** a combinational, state-based (Moore) signal. The TB samples it on the falling edge of `Clock`.
