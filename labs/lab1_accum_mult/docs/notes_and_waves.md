# Lab 1: Detailed notes, ASSUMPTIONS & waveforms

## Waveforms

Captured with GTKWave (`make sim D=labs/lab1_accum_mult T=<tb> WAVE=1`), each edge checked against the testbench expectations:

| Image | Content |
|---|---|
| `docs/wave_e1.png` | Exp 1 (0–65 ns): all 4 (carry, overflow) combinations: `01`, `7F` (overflow), `80` (carry + overflow), `FF`, `01` (carry, no overflow) |
| `docs/wave_e2.png` | Exp 2 (0–80 ns): subtraction cases and overflow on subtraction; the asynchronous reset pulse at 40 ns clears `s_q` immediately, without waiting for `clk` |
| `docs/wave_e3.png` | Exp 3 (0–75 ns): load `A=0C`, `B=0B`, `p_q=0084` (`132`) after the 3rd edge; `d=5A` with `ea=eb=0` is not written to the registers |
| `docs/wave_e3_reset.png` | Exp 3 (200–305 ns): `rst_n` falls at 260 ns but `p_q` holds `003F` until the 265 ns edge, then clears (synchronous reset) |
| `docs/wave_e4.png` | Exp 4 (0–220 ns): `add`, `sub` (including negative results `FFFE`, `FF01`), `mul` (`0084`, `FE01`), 2-cycle latency |

## ASSUMPTIONS / OPEN QUESTIONS

1. **Figure 1 (`accum8`):** assumes the adder takes input `A` directly; register `a_q` is only for display.
2. **Exp 1 width:** the handout says "4-bit adder" but the figure is an 8-bit accumulator → `adder_n` is parameterized by `N` and exhaustively checked for both `N=4` and `N=8`.
3. **Carry on subtraction:** uses `b = ~B`, `cin = 1`, so `c_q = 1` means no borrow.
4. **Exp 3 document reference:** the handout says "pre lab 3", but the multiplier is actually in Pre-Lab 1 Ex. 2.
5. **`alu8` output format:** `add` is zero-extended to 16 bits (`9` significant bits), `sub` = `(a - b) mod 2^16`, `mul` = `16` bits, any other `sel` = `0`; reset is synchronous.
6. **`hex7seg`:** the active-low 7-segment table is only checked for consistency in simulation, not against the DE10-Standard manual.
