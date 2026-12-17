# STATUS — P1 Digital RTL Fundamentals & 9-bit Processor

**Quy tắc:** chỉ đổi sang `PASS` khi có file log tương ứng trong `results/` (cột Bằng chứng).
Trạng thái dùng: `PLANNED` → `IN PROGRESS` → `PASS` | `OPEN` (đã làm nhưng chưa đạt, ghi lý do).
Cập nhật lần cuối: 2026-12-16

## Gate (theo tài liệu P1 mục 4.9)

| Gate | Nội dung | Trạng thái | Bằng chứng |
|---|---|---|---|
| G0 | Scope + toolchain: simulator chạy được, kiểm kê đề GV | PASS (toolchain) | results/labs_lab0_smoke__tb_counter4.log |
| G1 | FSM/Datapath: Lab 1–2 | PASS (sim) | results/labs_lab1_accum_mult__tb_*.log; results/labs_lab2_fsm_morse__tb_*.log; results/labs_lab2_fsm_morse__mutation_check.log |
| G2 | RTL methodology: Soda/Laser mini-system | PLANNED (làm sau, ngoài Lab 0–6) | — |
| G3 | CPU V1 (Lab 4): V1-T01..T08 | PASS (sim + Quartus A&S) | results/labs_lab4_cpu_v1__tb_e1_proc.log, results/labs_lab4_cpu_v1__tb_e2_system.log, results/quartus/lab4_* |
| G4 | CPU V2 (Lab 5): V2-T01..T09 | PASS (sim + STA 50 MHz) | results/labs_lab5_cpu_v2__tb_v2_*.log, results/labs_cpu__mutation_check.log, results/quartus/lab5_top_sys__top_sys_v2.sta.summary |
| G5 | FPU 8-bit/9-bit (Lab 3 & Lab 6): V3 unit tests | PASS (sim, 8-bit & 9-bit) | results/labs_lab3_fpu8__tb_fpu8.log, results/labs_lab6_cpu_v3__tb_fpu9.log |
| G6 | Tích hợp addf (Lab 6) + regression V1–V3 | PASS (sim + STA 50 MHz) | results/labs_lab6_cpu_v3__tb_v3_*.log, results/labs_cpu__xrand_check.log, results/quartus/lab6_top_sys__top_sys_v3.sta.summary |

## Lab ledger

| Lab | Thư mục | Trạng thái | Bằng chứng | Ghi chú |
|---|---|---|---|---|
| Lab 1 accumulator + multiplier | labs/lab1_accum_mult | PASS (sim) | results/labs_lab1_accum_mult__tb_*.log; results/quartus/lab1_* | Quartus A&S (`5CSXFC6D6F31C6`): PASS. RTL Viewer: NOT RUN. Board: NOT RUN (không có kit). Assumptions: xem README lab |
| Lab 2 FSM / Morse | labs/lab2_fsm_morse | PASS (sim) | results/labs_lab2_fsm_morse__tb_e1_fsm.log, results/labs_lab2_fsm_morse__tb_e1_fsm0.log, results/labs_lab2_fsm_morse__tb_e2_fsm_bin.log, results/labs_lab2_fsm_morse__tb_e3_sr.log, results/labs_lab2_fsm_morse__tb_e4_morse.log, results/labs_lab2_fsm_morse__mutation_check.log; results/quartus/lab2_* | Exp1–4 PASS sim, đủ waveform; lint 0 cảnh báo; phá thử Exp1–4 đạt. Quartus A&S (`5CSXFC6D6F31C6`): PASS, có báo cáo State Machines Exp2. RTL Viewer: NOT RUN. Board: NOT RUN (không có kit) |
| Lab 3 FPU 8-bit | labs/lab3_fpu8 | PASS (sim) | results/labs_lab3_fpu8__tb_fpu8.log; results/quartus/lab3_* | T01–T08 + vét cạn 131 072 tổ hợp (0 mismatch); lint 0 cảnh báo; có waveform + phá thử. Quartus A&S (`5CSXFC6D6F31C6`): PASS (0 thanh ghi). RTL Viewer: NOT RUN. Board: NOT RUN (không có kit) |
| Lab 4 → CPU V1 | labs/lab4_cpu_v1 | PASS (sim + Quartus A&S) | results/labs_lab4_cpu_v1__tb_e1_proc.log, results/labs_lab4_cpu_v1__tb_e2_system.log, results/labs_lab4_cpu_v1__lint.log, results/labs_cpu__xrand_check.log, results/labs_cpu__mutation_check.log; results/quartus/lab4_* | V1-T01..T08 + opcode chưa dùng (`100`) + ROM/counter system PASS; `XRAND=1` 6/6 lượt (`tb_e1_proc`, `tb_e2_system`); lint 0 cảnh báo; phá thử 3/3 đạt; đủ 3 sơ đồ + 2 waveform. Quartus A&S (`5CSXFC6D6F31C6`): PASS (`proc` 103 reg, `top_e2` 113 reg). RTL Viewer / Board: NOT RUN |
| Lab 5 → CPU V2 | labs/lab5_cpu_v2 | PASS (sim + STA 50 MHz) | results/labs_lab5_cpu_v2__tb_v2_proc.log, results/labs_lab5_cpu_v2__tb_v2_system.log, results/labs_lab5_cpu_v2__lint.log, results/labs_cpu__xrand_check.log, results/labs_cpu__mutation_check.log; results/quartus/lab5_top_sys* | V2-T01..T09 + ISS 512 từ & chu kỳ (`LAT_*`) + `rst` khớp chu kỳ + biên `000/1FE/07F` + cross `prog_e2` + `led_count` PASS; `XRAND=1` 6/6 lượt (`tb_v2_proc`, `tb_v2_system`); lint 0 cảnh báo; phá thử 6/6 lỗi cố ý + 1 ca kiểm tương đương A7 (`st` bỏ `T5`) đạt; đủ 3 sơ đồ + 2 waveform. Quartus A&S + STA (`5CSXFC6D6F31C6`): PASS (`Fmax = 119.69 MHz`, setup `+11.645 ns` Slow 85C, hold `+0.155 ns` Fast 0C; 135 reg, 1 152 block memory bits). RTL Viewer / Board: NOT RUN |
| Lab 6 → CPU V3 | labs/lab6_cpu_v3 | PASS (sim + STA 50 MHz) | results/labs_lab6_cpu_v3__tb_fpu9.log, results/labs_lab6_cpu_v3__tb_v3_proc.log, results/labs_lab6_cpu_v3__tb_v3_system.log, results/labs_lab6_cpu_v3__lint.log, results/labs_cpu__xrand_check.log, results/labs_cpu__mutation_check.log; results/quartus/lab6_* | FPU 9-bit vét cạn 524 288 tổ hợp (`0 mismatch`) + V2 suite + `addf` (cả tràn trên `0EF+0EF -> 000`) + ISS 512 từ + `AddSubF` + `addf_demo` PASS; `XRAND=1` 6/6 lượt (`tb_v3_proc`, `tb_v3_system`); lint 0 cảnh báo; phá thử 3/3 đột biến riêng đạt; đủ sơ đồ + waveform. Quartus A&S + STA (`5CSXFC6D6F31C6`): PASS (`Fmax = 58.52 MHz`, setup `+2.913 ns` Slow 85C, hold `+0.171 ns` Fast 0C; 153 reg). RTL Viewer / Board: NOT RUN |

Ghi chú: CPU phát triển tuần tự qua `labs/lab4_cpu_v1`, `labs/lab5_cpu_v2`, `labs/lab6_cpu_v3` để V1, V2, V3 cùng chạy độc lập trong `scripts/regress.sh` (mốc release dùng git tag trên repo).
