# 8-bit FPU spec (Lab 3)

## Format

| Bit | 7 | 6..4 | 3..0 |
|---|---|---|---|
| Field | S (sign) | E (exponent, bias 3) | F (fraction) |

Value = (−1)^S × 1.F × 2^(E−3). Mantissa with hidden bit: M = {1, F} (5 bits, 16..31 when scaled by 16).
E in [0..6] ⇒ |value| in [0.125, 15.5]. The smallest step (at E = 0) is 1/128.

## Conversion table (at least 10 numbers + boundary cases)

Every row was re-checked by hand before being used as evidence.

| Value | S | E | F | Hex code | Note |
|---|---|---|---|---|---|
| 1.0 | 0 | 011 | 0000 | `30` | |
| 2.0 | 0 | 100 | 0000 | `40` | |
| 1.5 | 0 | 011 | 1000 | `38` | |
| 0.75 | 0 | 010 | 1000 | `28` | |
| −0.75 | 1 | 010 | 1000 | `A8` | handout example |
| −3.375 | 1 | 100 | 1011 | `CB` | handout example (`11001011`) |
| −2.625 | 1 | 100 | 0101 | `C5` | |
| 8.0 | 0 | 110 | 0000 | `60` | |
| 1.0625 | 0 | 011 | 0001 | `31` | |
| 9.0 | 0 | 110 | 0010 | `62` | |
| 15.5 | 0 | 110 | 1111 | `6F` | largest (E ≤ 6) |
| 0.125 | 0 | 000 | 0000 | `00` | smallest; same code as "0" when `z = 1` |

## Bit-level policies (locked in the README, ASSUMPTION section)

| Item | Choice | Effect on the TB |
|---|---|---|
| Bits shifted out during alignment | `GUARD = 0` (shifted-out bits are dropped) | parameter `GUARD` |
| Rounding | truncate | fixed in the model |
| Result = 0 | `z = 1`, `result = ZERO_CODE` (`8'h00`) | parameter `ZERO_CODE` |
| Overflow (E > 6) | `ov = 1`, result not checked | fixed |
| Underflow (E < 0) | `UF_FLUSH = 1` (flush to 0: `z = 1`, `result = 8'h00`, `ov = 0`) | parameter `UF_FLUSH` |

## Hand-computed vectors (T01–T08 in the TB)

| Test | a | b | s | Operation | Exact result | Expected code | z | ov |
|---|---|---|---|---|---|---|---|---|
| T01 | `30` | `30` | 0 | 1 + 1 | 2.0 | `40` | 0 | 0 |
| T02 | `30` | `30` | 1 | 1 − 1 | 0 | `ZERO_CODE` | 1 | 0 |
| T03 | `28` | `A8` | 0 | 0.75 + (−0.75) | 0 | `ZERO_CODE` | 1 | 0 |
| T04 | `CB` | `28` | 0 | −3.375 + 0.75 | −2.625 | `C5` | 0 | 0 |
| T05 | `28` | `A8` | 1 | 0.75 − (−0.75) | 1.5 | `38` | 0 | 0 |
| T06 | `6F` | `6F` | 0 | 15.5 + 15.5 | 31 (overflow) | — | 0 | 1 |
| T07 | `60` | `31` | 0 | 8 + 1.0625 | 9.0625 → truncated to 9.0 | `62` | 0 | 0 |
| T08 | `60` | `31` | 1 | 8 − 1.0625 | 6.9375 | GUARD = 0: `5C` (7.0); full precision: `5B` (6.75) | 0 | 0 |

T08 by hand with GUARD = 0: 1.0625 = 1.0001₂ × 2⁰; aligning to exponent 2³ shifts right by 3: `10001 >> 3 = 00010` (losing `001`). `10000 − 00010 = 01110` ⇒ normalize by shifting left 1: 1.1100₂ × 2² = 7.0 ⇒ `0_101_1100` = `5C`.
Self-check question: why is the result 7.0 larger than the exact 6.9375, when "truncation" usually makes a value smaller?
