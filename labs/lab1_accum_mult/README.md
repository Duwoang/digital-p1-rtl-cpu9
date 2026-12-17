# Lab 1: Accumulator, Multiplier & ALU

Builds the basic datapath blocks (`fa` → `adder_n` → `mult8`, the registered/pipelined `accum8`, `reg_mult8`, `alu8`) before moving on to FSMs and the 9-bit CPU.

## Design

- Main blocks: `rtl/accum8.sv` (async reset, `c_q`/`v_q`), `rtl/reg_mult8.sv` (enables `ea`/`eb`, 3-cycle latency, sync reset), `rtl/alu8.sv` (`sel` add/sub/mul, 2-cycle latency), `rtl/hex7seg.sv`.
- Diagrams: [diagram_e1_e2.png](docs/diagram_e1_e2.png), [diagram_e3.png](docs/diagram_e3.png), [diagram_e4.png](docs/diagram_e4.png) (sources in `docs/diagrams_src/`).
- **Takeaway:** keep unsigned carry (`c[N]`) and signed overflow (`c[N] ^ c[N-1]`) separate, use two's complement (`~B + 1`) for subtraction, and distinguish synchronous from asynchronous reset in `always_ff`.

## Verification

| TB | What it checks | Log |
|---|---|---|
| `tb_adder_n`, `tb_mult8` | Exhaustive 4/8-bit addition (`tb_adder_n`) and all `65,536` `8×8` multiplications (`tb_mult8`) | `results/labs_lab1_accum_mult__tb_adder_n.log`, `...__tb_mult8.log` |
| `tb_e1_accum`, `tb_e2_addsub` | All 4 carry/overflow combinations, async reset mid-run (T12), `300–400` random cases | `results/labs_lab1_accum_mult__tb_e1_accum.log`, `...__tb_e2_addsub.log` |
| `tb_e3_regmult`, `tb_e4_alu`, `tb_hex7seg` | Enables `ea`/`eb`, sync reset, 2-cycle `add`/`sub`/`mul`, 7-segment table | `results/labs_lab1_accum_mult__tb_e3_regmult.log`, `...__tb_e4_alu.log`, `...__tb_hex7seg.log` |

Mutation checks (on a temporary copy): removing `^ c[N-1]` from `ovf` → `tb_adder_n` FAIL; removing `or negedge rst_n` from `accum8` → `tb_e1_accum` T12 FAIL.

## Results

- **Sim & lint:** `7/7` testbenches PASS (`make sim D=labs/lab1_accum_mult T=<tb>`); `make lint` `0` warnings (`results/labs_lab1_accum_mult__lint.log`).
- **Waveforms:** `docs/wave_e1.png`, `docs/wave_e2.png`, `docs/wave_e3.png`, `docs/wave_e3_reset.png`, `docs/wave_e4.png` (details in [docs/notes_and_waves.md](docs/notes_and_waves.md)).
- **Quartus (`5CSXFC6D6F31C6`):** `accum8` (`18` reg, `19` ALUT, `29` pins), `reg_mult8` (`32` reg, `141` ALUT, `44` pins), `alu8` (`35` reg, `180` ALUT, `37` pins), `0` errors ([results/quartus/README.md](../../results/quartus/README.md)).

## Assumptions & limits

- Open choices (role of `a_q`, `c_q` during subtraction, `alu8` result format, synchronous reset in the ALU) are recorded in [docs/notes_and_waves.md](docs/notes_and_waves.md).
- Functional simulation (Verilator 5.020) and Quartus A&S only; no RTL Viewer capture, DE10-Standard pin manual not cross-checked.

AI assistance: testbench and test infrastructure (first version), automation scripts, diagrams. The RTL follows a reference template that I read, understood and verified; I re-ran every result myself.
