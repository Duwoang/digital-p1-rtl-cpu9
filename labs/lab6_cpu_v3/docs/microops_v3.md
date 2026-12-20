# CPU V3 micro-operation table (additions for `addf`)

The fetch (`T0..T2`) and all V2 instructions (`mv`, `mvi`, `add`, `sub`, `ld`, `st`, `mvnz`) are unchanged.
`Gout` is widened to 2 bits (`10` = select `G`, `01` = select `GF`), and registers `AF`, `BF`, `GF` are added for `fpu9_addsub` (both FPU operands come from registers, not from the bus):

| Instruction | T3 | T4 | T5 | T6 |
|---|---|---|---|---|
| `addf Rx,Ry` | `Rout = Xreg`, `AFin = 1` | `Rout = Yreg`, `BFin = 1` | `GFin = 1` (`s = 0`, FPU inputs `AF`, `BF`) | `Gout = 2'b01`, `Rin = Xreg` |

v1.0 loaded `GF` in T4 straight from the bus (`Rout = Yreg`, `GFin = 1`) and wrote `Rx` in T5. That put `IR → decoder → BusWires → fpu9_addsub → GF` in one cycle and halved `Fmax`. v1.1 registers `Ry` in `BF` first, so the FPU path starts at `AF`/`BF`; `addf` now takes 7 cycles instead of 6.

Note: `addf` only updates `GF` and leaves `G` untouched, so an `mvnz` after `addf` still tests the `G` result of the previous `add`/`sub`.
