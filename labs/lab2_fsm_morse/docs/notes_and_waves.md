# Lab 2: Handout questions, waveforms & ASSUMPTIONS

## Handout questions

- **Exp 2, encoding comparison:** one-hot (Exp 1) uses **9 flip-flops** (one bit per state; state decode reads a single bit); the 4-bit binary code (Exp 2) uses **4 flip-flops** (but state decode compares all 4 bits, and the 7 unused codes `1001..1111` need a `default: next = A` branch). Quartus 18.1 State Machines report (`5CSXFC6D6F31C6`): `User-Encoded` keeps the Table 3 codes (**4 registers, 5 ALUTs**); `One-Hot` re-encodes to a modified one-hot (A = all zeros, `state.A` bit inverted), giving **8 registers, 12 ALUTs**. For this small FSM, binary saves both FFs and ALUTs; the less-logic / higher-speed advantage of one-hot shows up in larger FSMs.
- **Exp 3, is one shift register enough?** **Yes.** **One 4-bit shift register** holding the last 4 bits of `w` (`q[3:0]`), plus a counter/`valid` flag that counts 4 cycles after reset to block an early `z = 1`; then `z = (&q) | (~|q)`. Using two registers reset to opposite values (`0000` and `1111`), as in Figure 4, removes the need for the `valid` counter.

## Waveforms

Exp 1: GTKWave captures. Exp 2–4: regenerated with `bash scripts/make_waves.sh`.

| Image | Content |
|---|---|
| `docs/wave_e1_table1.png` | Exp 1 Table 1 (0–210 ns): sync reset to `001` (A); five `0`s go B→C→D→E (`z=1` for 2 cycles, overlap); five `1`s go F→G→H→I (`z=1`); sequence breaks I→B→F→G→B, D→F |
| `docs/wave_e1_table2.png` | Exp 1 Table 2 (0–130 ns): consecutive `0`/`1` runs give `z=1` as in Table 1, with A encoded as `000000000` |
| `docs/wave_e1_table2_reset.png` | Exp 1 Table 2 (190–310 ns): `resetn` falls at 280 ns but `y` returns to A only at the next edge, 285 ns (synchronous reset) |
| `docs/wave_e2.png` | Exp 2 (`fsm_binary`, 0–180 ns): `0000` → `0001..0100` (`z=1`) → `0101..1000` (`z=1`) |
| `docs/wave_e3.png` | Exp 3 (`seq_detect_sr`, 0–180 ns): after reset `q1=0000`, `q0=1111`, so `z=0`; four `0`s or four `1`s drive `z=1` |
| `docs/wave_e4.png` | Exp 4 (`part4`, 250–500 ns, `SW=000`, letter A): pressing `KEY[1]=0` loads `data=0010`, `size=2` → dot (`LEDR=01`) for 4 cycles, `OFF`, dash (`LEDR=10`) for 4 cycles → `IDLE` |

## ASSUMPTIONS / OPEN QUESTIONS

1. **Reset:** Exp 1–3 use `SW0` as a synchronous active-low reset; Exp 4 uses `KEY0` as an asynchronous reset (not the old Pre-Lab `posedge rst` skeleton).
2. **Table numbering:** the binary table is Table 2 in the Pre-Lab but Table 3 in the Lab.
3. **Exp 1 bit names:** `y0 = A, ..., y8 = I`; `LEDR8..0 = y8..y0`, `LEDR9 = z`.
4. **Exp 3 shift registers:** share the synchronous reset switch with Exp 1; `u_sr1` resets to `4'b0000`, `u_sr0` resets to `4'b1111`, `z = (&q1) | (~|q0)`.
5. **Exp 4 Morse stop condition:** "size equals 1" is the last symbol (`size <= 3'd1` when the `ON` phase ends, then go to `IDLE`).
6. **Exp 4 timing & LEDs:** dot → `LEDR0`, dash → `LEDR1`; `HALF_SEC = 4` in simulation (`25,000,000` for 0.5 s at 50 MHz). `data`/`size` update at the end of the `ON` phase.
7. **Exp 4 `KEY1` button:** sampled active-low (`~KEY[1]`) in `IDLE`, latching `SW` into `data`/`size`, so changing `SW` mid-letter has no effect; holding the button too long replays the letter.
8. **HDL:** SystemVerilog is used throughout for consistency, even though a few places in the handout say "VHDL".
