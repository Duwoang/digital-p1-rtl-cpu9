# Lab 3: Waveform notes & ASSUMPTIONS (8-bit FPU)

## Waveform (`docs/wave_fpu8.png`)

Regenerated with `bash scripts/make_waves.sh`. Each vector `T01..T08` is held for `1 ns` and matches the vector table in [docs/spec_fpu8.md](spec_fpu8.md):

| Time | Test | `result` | Flags |
|---|---|---|---|
| 0–1 ns | T01: `1 + 1` | `01000000` (`2.0`) | |
| 1–2 ns | T02: `1 − 1` | `00000000` | `z = 1` |
| 2–3 ns | T03: `0.75 + (−0.75)` | `00000000` | `z = 1` |
| 3–4 ns | T04: `−3.375 + 0.75` | `11000101` (`−2.625`) | |
| 4–5 ns | T05: `0.75 − (−0.75)` | `00111000` (`1.5`) | |
| 5–6 ns | T06: `15.5 + 15.5` | `00000000` (overflow) | `ov = 1` |
| 6–7 ns | T07: `8 + 1.0625` | `01100010` (`9.0`, truncated) | |
| 7–8 ns | T08: `8 − 1.0625` | `01011100` (`7.0`, `GUARD = 0`) | |

## ASSUMPTIONS / OPEN QUESTIONS

1. **`GUARD = 0`:** bits shifted out during alignment are dropped (`8 − 1.0625` → `0x5C` = `7.0`).
2. **Rounding:** truncation toward zero on the magnitude.
3. **Zero code:** `z = 1`, `result = 8'h00` (`0x00` is also `+0.125`, so `z` must be checked first).
4. **Overflow (`E > 6`):** flag `ov = 1` (as in Pre-Lab 3); `result` is not guaranteed (`8'h00`).
5. **Underflow (`E < 0`):** `UF_FLUSH = 1`, flushed to `0` (`z = 1`, `result = 8'h00`, `ov = 0`).
6. **Input `E = 7`:** handled like any normalized number, in both the RTL and the exhaustive sweep.
7. **Purely combinational:** no controller/`Done`; this is the basis for `fpu9_addsub` in Lab 6 (4-bit exponent, bias 7, `E_MAX = 14`).
