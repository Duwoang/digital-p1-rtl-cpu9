# Lab 2: FSM Sequence Detector & Morse Encoder

Compares three implementations of a 9-state FSM (one-hot Table 1, modified one-hot Table 2, binary `enum`) and extends it into a Morse code transmitter (`part4`), building clean FSM habits for the CPU controller.

## Design

- **Exp 1–2:** detector for four consecutive `0`s or `1`s (overlapping): `rtl/fsm_onehot.sv` + `rtl/dff_r.sv`, `rtl/fsm_onehot0.sv`, `rtl/fsm_binary.sv` ([equations.md](docs/equations.md)).
- **Exp 3–4:** detector built from two shift registers (`rtl/seq_detect_sr.sv`, `rtl/shift_reg4.sv`) and a Morse transmitter for A–H (`rtl/part4.sv`, `rtl/modulo_counter.sv`).
- Diagrams: [diagram_e1_table1.png](docs/diagram_e1_table1.png), [diagram_e1_table2.png](docs/diagram_e1_table2.png), [diagram_e2_fsm.png](docs/diagram_e2_fsm.png), [diagram_e3.png](docs/diagram_e3.png), [diagram_e4_fsm.png](docs/diagram_e4_fsm.png), [diagram_e4_datapath.png](docs/diagram_e4_datapath.png).
- **Takeaway:** use an `enum` plus default assignments at the top of `always_comb` to avoid latches and let Quartus extract the State Machines table; rename `dff` → `dff_r` to avoid the `DFF` primitive (Warning 12018); wrap loops in `generate ... endgenerate` for Quartus 18.1.

## Verification

| TB | What it checks | Log |
|---|---|---|
| `tb_e1_fsm`, `tb_e1_fsm0`, `tb_e2_fsm_bin` | `y` and `z` over `T01–T08` + `20,000` random cycles (`common/fsm9_tb_body.svh`) | `results/labs_lab2_fsm_morse__tb_e1_fsm.log`, `...__tb_e1_fsm0.log`, `...__tb_e2_fsm_bin.log` |
| `tb_e3_sr` | `z` matches Exp 1 right after reset, `q1`/`q0` = the last 4 bits of `w` (`20,000` cycles) | `results/labs_lab2_fsm_morse__tb_e3_sr.log` |
| `tb_e4_morse` | All 8 letters A–H (dot/dash, LSB first, `HALF_SEC=4`), async reset `KEY0` | `results/labs_lab2_fsm_morse__tb_e4_morse.log` |

Mutation checks: `bash scripts/mutation_check_lab2.sh` catches `4/4` Exp 1 mutants ([mutation_check.log](../../results/labs_lab2_fsm_morse__mutation_check.log)); 3 intentional bugs in Exp 2–4 (dropping `I`, wrong `u_sr0` reset, wrong `size <= 1`) also FAIL immediately.

## Results

- **Sim & lint:** `5/5` TBs PASS (`7950/20000` cycles with `z=1`, consistent across Exp 1–3); `make lint` `0` warnings; all 6 waveform images `docs/wave_e*.png`.
- **Quartus (`5CSXFC6D6F31C6`):** `fsm_onehot`/`0` `9` reg; `fsm_binary` `4` reg / `5` ALUT (`User-Encoded`) vs `8` reg / `12` ALUT (`One-Hot`); `seq_detect_sr` `8` reg; `part4` `35` reg ([notes_and_waves.md](docs/notes_and_waves.md)).

## Assumptions & limits

- ASSUMPTION details (Exp 3 reset, `KEY1`, Morse termination), the waveform table and answers to the handout questions are in [docs/notes_and_waves.md](docs/notes_and_waves.md).
- Functional simulation only (Exp 4 uses `HALF_SEC = 4`, no debounce) and Quartus A&S; no RTL Viewer capture, no board run.

AI assistance: testbench and test infrastructure (first version), automation scripts, diagrams. The RTL, design decisions and interpretation of results are mine; I re-ran every result myself.
