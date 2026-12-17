# CPU V1 micro-operation table

Source: Pre-Lab 4 Table 1 (instructions), Table 2 (signals per time step). T0 of every instruction: `IRin` (when `Run = 1` in T0, go to T1 at the next rising edge).

| Instruction | T1 | T2 | T3 |
|---|---|---|---|
| `mv Rx,Ry` | `Rout = Yreg`, `Rin = Xreg`, `Done = 1` | — | — |
| `mvi Rx,#D` | `DINout = 1`, `Rin = Xreg`, `Done = 1` | — | — |
| `add Rx,Ry` | `Rout = Xreg`, `Ain = 1` | `Rout = Yreg`, `Gin = 1` (`AddSub = 0`) | `Gout = 1`, `Rin = Xreg`, `Done = 1` |
| `sub Rx,Ry` | `Rout = Xreg`, `Ain = 1` | `Rout = Yreg`, `AddSub = 1`, `Gin = 1` | `Gout = 1`, `Rin = Xreg`, `Done = 1` |

Next state:

| Current | Condition | Next |
|---|---|---|
| T0 | `Run = 1` (otherwise stay in `T0`) | `T1` |
| T1 | `mv` or `mvi` | `T0` |
| T1 | `add` or `sub` | `T2` |
| T2 | (always, for `add`/`sub`) | `T3` |
| T3 | (always, for `add`/`sub`) | `T0` |

Self-check notes:

1. `add` needs two operands (Rx and Ry), so Rx is held in register `A` in T1 before Ry is put on the bus in T2; `mv` moves a single operand over the bus straight into Rx.
2. In T2 of `add`, the bus carries `Ry` (`Rout = Yreg`) while the adder sees `A`, latched at the rising edge that ends T1 (that is, `Rx`).
3. `G` is latched at the rising edge that ends T2 (`Gin = 1`). `Sum` cannot be written straight into `Rx` in T2, because data written into `Rx` must come over `BusWires`, and in T2 the bus is busy carrying `Ry`.
4. Without the default `Rin = '0` at the top of `always_comb`, branches that do not assign `Rin` would keep the old value and infer an unintended latch.
5. `add R3,R3`: in T1 `A <= R3`, in T2 the bus carries `R3`, so `Sum = R3 + R3` is latched into `G`, and T3 writes `G` into `R3`; it works correctly when `Rx == Ry`.
