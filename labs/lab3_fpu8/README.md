# Lab 3: 8-bit Floating-Point Adder/Subtractor (`fpu8_addsub`)

A purely combinational 8-bit FPU block, the direct predecessor of the `fpu9_addsub` integrated into CPU V3 in Lab 6.

## Design

- Four modules ([diagram_fpu8.png](docs/diagram_fpu8.png), detailed spec in [docs/spec_fpu8.md](docs/spec_fpu8.md)): `rtl/fpu8_compare.sv` (magnitude compare + swap) → `rtl/fpu8_align_addsub.sv` (right shift + mantissa add/sub) → `rtl/fpu8_normalize.sv` (normalization + 5-bit signed exponent) → `rtl/fpu8_addsub.sv` (result assembly, flags `z`, `ov`).
- 8-bit format: `[7]` S, `[6:4]` E (bias 3), `[3:0]` F (`1.F × 2^(E−3)`).
- **Takeaway:** lock the bit-level policies (`GUARD=0`, truncation, `UF_FLUSH=1`, `ov` when `E > 6`) before writing RTL; check that the `always_comb` logic synthesizes to `0` registers and `0` latch warnings.

## Verification

| TB | What it checks | Log |
|---|---|---|
| `tb_fpu8` | `8` hand-computed vectors (`T01–T08`) + exhaustive `131,072` combinations (`256×256×2`) against an integer model | `results/labs_lab3_fpu8__tb_fpu8.log` |

Mutation checks (on a temporary copy): removing the left normalization in `fpu8_normalize.sv` → `22` FAIL lines; forcing `ov = 0` → `22` FAIL lines.

## Results

- **Sim & lint:** `tb_fpu8` PASS (`ok=97192 zero=512 ov=30720 uf=2648 mismatch=0`); `make lint D=labs/lab3_fpu8` PASS (`0` warnings).
- **Waveform:** [docs/wave_fpu8.png](docs/wave_fpu8.png) (per-vector details in [docs/notes_and_waves.md](docs/notes_and_waves.md)).
- **Quartus (`5CSXFC6D6F31C6`):** `0` registers, `65` ALUTs, `27` pins, `0` errors (`results/quartus/lab3_fpu8__fpu8_addsub.map.summary`).

## Assumptions & limits

- The `GUARD = 0`, `UF_FLUSH = 1`, `ZERO_CODE = 8'h00` policies are detailed in [docs/spec_fpu8.md](docs/spec_fpu8.md) and [docs/notes_and_waves.md](docs/notes_and_waves.md).
- Functional simulation (Verilator) and Quartus A&S only; not IEEE 754 (no subnormals/NaN/∞), no RTL Viewer capture, no board run.

AI assistance: testbench and test infrastructure (first version), automation scripts, diagrams. The RTL, design decisions and interpretation of results are mine; I re-ran every result myself.
