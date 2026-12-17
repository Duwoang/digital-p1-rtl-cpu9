# CPU V2 micro-operation table

The memory has a registered input: `proc` sets `ADDR` at the end of cycle `k`, the RAM latches the address at the end of cycle `k+1`, and `DIN` is valid in cycle `k+2`.

3-cycle fetch timeline (`T0 → T1 → T2`):
- `T0` (when `Run = 1`): put `R7` (`PC`) on the bus, assert `ADDRin` and `incr_PC`. End of `T0`: `ADDR <= PC`, `R7 <= PC + 1`.
- `T1`: wait for the RAM to latch `addr_q <= ADDR` at the end of `T1`.
- `T2`: `DIN = mem[PC]` is valid; assert `IRin` to latch the instruction into `IR` at the end of `T2`.

## Fetch (common to every instruction)

| Step | Signals | Meaning |
|---|---|---|
| T0 | `if (Run)`: `Rout = R7`, `ADDRin = 1`, `incr_PC = 1` | Load `ADDR <= PC`, increment `PC <= PC + 1` |
| T1 | (wait) | RAM latches `ADDR` at the rising edge ending `T1` |
| T2 | `IRin = 1` | Latch `IR <= DIN` at the rising edge ending `T2` |

## Execute (`T3`, `T4`, `T5`)

| Instruction | T3 | T4 | T5 |
|---|---|---|---|
| `mv Rx,Ry` | `Rout = Yreg`, `Rin = Xreg` | — | — |
| `mvi Rx,#D` | `Rout = R7`, `ADDRin = 1`, `incr_PC = 1` | (wait for the RAM to latch `ADDR`) | `DINout = 1`, `Rin = Xreg` |
| `add Rx,Ry` | `Rout = Xreg`, `Ain = 1` | `Rout = Yreg`, `Gin = 1` (`AddSub = 0`) | `Gout = 1`, `Rin = Xreg` |
| `sub Rx,Ry` | `Rout = Xreg`, `Ain = 1` | `Rout = Yreg`, `AddSub = 1`, `Gin = 1` | `Gout = 1`, `Rin = Xreg` |
| `ld Rx,[Ry]` | `Rout = Yreg`, `ADDRin = 1` | (wait for the RAM to latch `ADDR`) | `DINout = 1`, `Rin = Xreg` |
| `st Rx,[Ry]` | `Rout = Yreg`, `ADDRin = 1` | `Rout = Xreg`, `DOUTin = 1`, `W_D = 1` | (RAM writes `mem[ADDR] <= DOUT` at the end of `T5`; `W_D = 0`) |
| `mvnz Rx,Ry` | `if (G != 0)`: `Rout = Yreg`, `Rin = Xreg` | — | — |

Self-check notes:

1. `PC` (`R7`) is incremented already in `T0`, so by `T3`, when `mv R5,R7` executes, `R7` already points to the next instruction.
2. `mvi` increments `PC` twice (`T0` for the opcode and `T3` for the immediate); `#D` is valid on `DIN` in `T5`.
3. `W` is a flip-flop, so asserting `W_D = 1` in `T4` makes `W = 1` throughout `T5`; the RAM performs the write at the rising edge ending `T5`, while `ADDR` (`Ry`) and `DOUT` (`Rx`) are still held and not yet overwritten by the next instruction.
4. `R7in` and `incr_PC` are never asserted in the same cycle in the table above; `pc_count` still gives `R7in` priority over `incr_PC`.
5. `mvnz` tests `G != 0`; `G` is changed only by `add` and `sub` (so `mv`, `mvi`, `ld`, `st` in between do not clear the `G` condition).
6. When `Run = 0` in `T0`, the FSM stays in `T0` with every control signal at 0, so `ADDR` holds and the CPU does not fetch.
