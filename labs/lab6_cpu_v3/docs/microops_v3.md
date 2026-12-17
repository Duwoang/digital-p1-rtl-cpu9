# CPU V3 micro-operation table (additions for `addf`)

The fetch (`T0..T2`) and all V2 instructions (`mv`, `mvi`, `add`, `sub`, `ld`, `st`, `mvnz`) are unchanged.
`Gout` is widened to 2 bits (`10` = select `G`, `01` = select `GF`), and registers `AF`, `GF` are added for `fpu9_addsub`:

| Instruction | T3 | T4 | T5 |
|---|---|---|---|
| `addf Rx,Ry` | `Rout = Xreg`, `AFin = 1` | `Rout = Yreg`, `GFin = 1` (`s = 0`) | `Gout = 2'b01`, `Rin = Xreg` |

Note: `addf` only updates `GF` and leaves `G` untouched, so an `mvnz` after `addf` still tests the `G` result of the previous `add`/`sub`.
