# Lab 6: 9-bit FPU vectors, critical path, waveforms & ASSUMPTIONS

## Hand-computed `fpu9` vectors (bias 7, `E_MAX = 14`)

| Value | Code | Value | Code |
|---|---|---|---|
| `1.0` | `070` | `8.0` | `0A0` |
| `2.0` | `080` | `1.0625` | `071` |
| `1.5` | `078` | `9.0` | `0A2` |
| `0.75` / `−0.75` | `068` / `168` | `7.0` / `6.75` | `09C` / `09B` |
| `−3.375` | `18B` | `248` (`E = 14`, largest) | `0EF` |
| `−2.625` | `185` | | |

## Waveforms, registers & Quartus critical path (`5CSXFC6D6F31C6`)

| Image | Content |
|---|---|
| `docs/wave_fpu9.png` | 9-bit FPU `fpu9_addsub` (0–8 ns): the 8 hand-computed vectors `T01..T08` (`080`, `000` with `z=1`, `185`, `078`, `ov=1`, `0A2`, `09C`) |
| `docs/wave_v3_system.png` | V3 `top_sys` running `addf_demo`: `W` pulses write `LEDR` in turn `07C → 084 → 08A → 090 → 093 → 096` (`1.75 → 5.5`) |

- **Register count:** `top_sys` V3 `v1.1` (**`163` reg**, was `153` in `v1.0`) = V2 (`135` reg) + `AF` (`9`) + `BF` (`9`) + `GF` (`9`) + `Tstep_Q.T6` (`1`, FSM went from 6-state to 7-state one-hot). `fpu9_addsub` is purely combinational (`0` reg, `30` pins).
- **Critical path (`results/quartus/lab6_top_sys__critical_path.txt`):** `Fmax` improves from **`v1.0: 58.52 MHz → v1.1: 93.23 MHz`** (Slow 1100mV 85C; still below `100 MHz` / V2 `119.69 MHz`).
  - `v1.0` (`Data Delay = 16.823 ns`, `Setup Slack = +2.913 ns`): `proc:u_proc|regn:u_ir|Q[4]` → `decY`/`Rout` decode → `BusWires` → combinational `fpu9_addsub` → `proc:u_proc|regn:u_gf|Q[8]`.
  - `v1.1` (`Data Delay = 10.433 ns`, `10` logic levels, `Setup Slack = +9.274 ns`): `proc:u_proc|regn:u_bf|Q[2]` → `u_fpu|u_cmp` (`LessThan0`) → `u_fpu|u_alu` (`ShiftRight0` → `ms_aligned` → `Add0`) → `u_fpu|u_norm` (`Add1`) → `u_fpu|result[4]` → `proc:u_proc|regn:u_gf|Q[4]`. The critical path now lies entirely inside `fpu9_addsub`.

## ASSUMPTIONS / OPEN QUESTIONS

1. **FPU policy:** same as Lab 3 (`GUARD = 0`, truncation, underflow flushed to `0`, zero code `9'h000`, overflow threshold `E_MAX = 14`).
2. **`addf` on overflow:** when `ov = 1`, `fpu9_addsub` outputs `result = 9'h000` and the CPU writes `000` into `Rx`. The testbench checks this behavior directly (`OV_CODE = 9'h000`, `CHECK_OV_CPU = 1`).
3. **`mvnz` after `addf`:** `mvnz` only tests `G` from `add/sub`, not `GF` (`MVNZ_G_ONLY = 1`).
4. **Opcode `addf = 111` & the `AddSubF` signal:** `111` is the only opcode left after `ld/st/mvnz = 100/101/110`. `proc` drives `AddSubF` from the FSM (default `0`) into `.s(AddSubF)` of `fpu9_addsub`, matching the extended spec.
5. **Combinational FPU & V3 latency** (declared via `LAT_FETCH = 3`, `LAT_SHORT = 1`, `LAT_LONG = 3`, `LAT_ADDF = 4` in `common/cpu9_tb_harness.svh`): since v1.1 `Ry` is first latched into `BF` (`T4`), `fpu9_addsub` computes from `AF`/`BF` and is latched into `GF` in `T5`, and `Rx` is written in `T6`, so `addf` takes **7 cycles** (`T0..T6`; 6 cycles in v1.0); `mv`/`mvnz` = **4 cycles**; `mvi`/`add`/`sub`/`ld`/`st` = **6 cycles**.
6. **Reset & the `Resetn` name:** same as V2 (`Tstep_Q = T0`, `R7/PC = 0`, `W = 0` when `Resetn = 0`, asynchronous; `R0–R6`, `A`, `G`, `AF`, `BF`, `GF`, `IR`, `ADDR`, `DOUT` are not reset). The name `Resetn` follows the handout.
