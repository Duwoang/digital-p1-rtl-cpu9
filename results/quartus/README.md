# Quartus Prime 18.1: Analysis & Synthesis and Timing (Labs 1–6)

Device: Cyclone V `5CSXFC6D6F31C6` (DE10-Standard). `quartus_map` is run for Labs 1–6; Lab 5 and Lab 6 `top_sys` additionally run Fitter + Timing Analyzer (`quartus_fit`, `quartus_sta`) with `constraints/top_sys_50mhz.sdc` (`CLOCK_50`, 20 ns / 50 MHz).
Regenerate everything: `powershell -ExecutionPolicy Bypass -File scripts\quartus_map_all.ps1` (projects are created under `%TEMP%\p1_quartus`).

| Lab | Top | State Machine Processing | Registers | Block mem (bits) | Pins | Result / worst timing over all corners |
|---|---|---|---:|---:|---:|---|
| Lab 1 | `accum8` | Auto | 18 | 0 | 29 | 0 errors |
| Lab 1 | `reg_mult8` | Auto | 32 | 0 | 44 | 0 errors |
| Lab 1 | `alu8` | Auto | 35 | 0 | 37 | 0 errors |
| Lab 2 Exp1 | `fsm_onehot` | Auto | 9 | 0 | 13 | 0 errors |
| Lab 2 Exp1 | `fsm_onehot0` | Auto | 9 | 0 | 13 | 0 errors |
| Lab 2 Exp2 | `fsm_binary` | User-Encoded | 4 | 0 | 8 | 0 errors |
| Lab 2 Exp2 | `fsm_binary` | One-Hot | 8 | 0 | 8 | 0 errors |
| Lab 2 Exp3 | `seq_detect_sr` | Auto | 8 | 0 | 12 | 0 errors |
| Lab 2 Exp4 | `part4` | Auto | 35 | 0 | 8 | 0 errors |
| Lab 3 | `fpu8_addsub` | Auto | 0 | 0 | 27 | 0 errors |
| Lab 4 Exp1 | `proc` (V1) | Auto (4-state one-hot) | 103 | 0 | 22 | 0 errors |
| Lab 4 Exp2 | `top_e2` (V1) | Auto (4-state one-hot) | 113 | 0 | 14 | 0 errors |
| Lab 5 | `top_sys` (V2) | Auto (6-state one-hot) | 135 | 1,152 | 12 | 0 errors; `Fmax = 119.69 MHz` (Slow 85C), setup `+11.645 ns` (Slow 85C), hold `+0.155 ns` (Fast 0C) |
| Lab 6 | `fpu9_addsub` | Auto | 0 | 0 | 30 | 0 errors |
| Lab 6 | `top_sys` (V3) | Auto (7-state one-hot) | 163 | 1,152 | 12 | 0 errors; `Fmax` `v1.0: 58.52 MHz → v1.1: 93.23 MHz` (Slow 85C), setup `+9.274 ns` (Slow 85C), hold `+0.183 ns` (Fast 0C) |

## Warnings in `.map.rpt`

- `18236` (all 15 projects): `NUM_PARALLEL_PROCESSORS` is not set in the `.qsf`; no effect on the design.
- `10850` (`top_e2`, `top_sys` V2/V3): the `.hex` file has fewer words than the declared ROM/RAM depth (`32` for the ROM, `128` for the RAM); the remaining words are `0`, harmless.
- `10230` (`top_e2`, `top_sys` V2/V3): each 3-digit line of the `.hex` file is read by `$readmemh` as 12 bits and truncated to 9 bits (`[8:0]`); harmless because every loaded word is `<= 9'h1FF`. Note that `$readmemh` cannot read `.mif`; the two correct ways to remove this warning are (1) `$readmemb` with a binary file of exactly 9 bits per line, or (2) dropping `$readmemh` from `initial` and using the synthesis attribute `(* ram_init_file = "...mif" *)` (or the IP Catalog) pointing to the `.mif` file.
- `276021` (`top_sys` V2/V3): Quartus infers `ram128x9` as a single-port `altsyncram` megafunction (`1,152` bits of block RAM); the message notes that the RAM output power-up value differs from discrete-register behavior.
- `10030` (`top_e2`): `rom32x9` is small (`32 x 9`), so it is synthesized as logic rather than inferred as block RAM.

## Architecture & timing notes

- **Labs 1–3:** `accum8` = `a_q` 8 + `s_q` 8 + `c_q` + `v_q`; `reg_mult8` = 8 + 8 + 16; `alu8` = 8 + 8 + `sel_q` 3 + 16; `seq_detect_sr` = 4 + 4; `fpu8_addsub` is purely combinational (0 registers).
- **Lab 2 Exp1 (`fsm_onehot`, `fsm_onehot0`):** `dff` was renamed to `dff_r` to avoid the Quartus `DFF` primitive (Warning 12018 gone); 9 registers.
- **Lab 2 Exp2, State Machines:** `User-Encoded` keeps the Table 3 codes (`A=0000` … `I=1000`); `One-Hot` re-encodes to a modified one-hot (8 FFs + inverted `state.A`).
- **Lab 2 Exp4 (`part4`):** Auto re-encodes `state` to 4-bit one-hot and removes `data[3]` (always 0) → 35 = `state` 4 + `data` 3 + `size` 3 + 25-bit counter.
- **Labs 4–6, State Machines & register counts:** Quartus recognizes the `Tstep_Q` FSM in `proc` and re-encodes it to one-hot (the `T0` bit is inverted so reset is all-zero): `4` FFs (`T0..T3`) in V1, `6` FFs (`T0..T5`) in V2 and V3 `v1.0`, and `7` FFs (`T0..T6`) in V3 `v1.1`:
  - V1 `proc`: `R0..R7` (72) + `IR` (9) + `A` (9) + `G` (9) + `Tstep_Q` (4) = **103**. `top_e2`: 103 + `counter5` (5) + `rom32x9 addr_q` (5) = **113**.
  - V2 `top_sys`: `R0..R6` (63) + `R7/PC` (9) + `IR` (9) + `A` (9) + `G` (9) + `Tstep_Q` (6) + `ADDR` (9) + `DOUT` (9) + `W` (1) + `sync2` (2) + `LEDR` (9) = **135**.
  - V3 `top_sys`: `v1.0`: V2 (`135`) + `AF` (9) + `GF` (9) = **153**; `v1.1`: `153` + `BF` (9) + `Tstep_Q.T6` (1) = **163**.
- **Unconstrained paths (`top_sys` V2 & V3 `.sta.rpt`):** `2` inputs (`Resetn`, `Run`; 29 paths) and `9` outputs (`LEDR[8:0]`; 9 paths) have no I/O delay or false-path constraint in `top_sys_50mhz.sdc`. The constraint covers register-to-register timing only.
- **Lab 6 critical path (`lab6_top_sys__critical_path.txt`):**
  - `v1.0` (`58.52 MHz`, `Data Delay = 16.823 ns`, `Setup Slack = +2.913 ns`): `proc:u_proc|regn:u_ir|Q[4]` → `decY` / `Rout` decode → `BusWires` → combinational `fpu9_addsub` → `proc:u_proc|regn:u_gf|Q[8]`.
  - `v1.1` (**`93.23 MHz`**, `Data Delay = 10.433 ns`, `10` logic levels, `Setup Slack = +9.274 ns`, Slow 1100mV 85C): `proc:u_proc|regn:u_bf|Q[2]` → `u_fpu|u_cmp` (`LessThan0`) → `u_fpu|u_alu` (`ShiftRight0` → `ms_aligned` → `Add0`) → `u_fpu|u_norm` (`Add1`) → `u_fpu|result[4]` → `proc:u_proc|regn:u_gf|Q[4]`. Adding `BF`/`T6` removes the IR/bus hop (`+59.3%` `Fmax`), leaving the critical path entirely inside `fpu9_addsub` (still below `100 MHz` / V2 `119.69 MHz`).
- **RTL Viewer:** no GUI captures yet; run `scripts/quartus_map_all.ps1`, open the `.qpf` under `%TEMP%\p1_quartus\` in Quartus Prime → **Tools → Netlist Viewers → RTL Viewer**.
