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
| G3 | CPU V1 (Lab 4): V1-T01..T08 | IN PROGRESS | — (log đưa lên cùng commit của lab) |
| G4 | CPU V2 (Lab 5): V2-T01..T09 | IN PROGRESS | — (log đưa lên cùng commit của lab) |
| G5 | FPU 8-bit/9-bit (Lab 3 & Lab 6): V3 unit tests | IN PROGRESS (8-bit Lab 3 PASS sim; 9-bit đưa lên cùng Lab 6) | results/labs_lab3_fpu8__tb_fpu8.log |
| G6 | Tích hợp addf (Lab 6) + regression V1–V3 | IN PROGRESS | — (log đưa lên cùng commit của lab) |

## Lab ledger

| Lab | Thư mục | Trạng thái | Bằng chứng | Ghi chú |
|---|---|---|---|---|
| Lab 1 accumulator + multiplier | labs/lab1_accum_mult | PASS (sim) | results/labs_lab1_accum_mult__tb_*.log; results/quartus/lab1_* | Quartus A&S (`5CSXFC6D6F31C6`): PASS. RTL Viewer: NOT RUN. Board: NOT RUN (không có kit). Assumptions: xem README lab |
| Lab 2 FSM / Morse | labs/lab2_fsm_morse | PASS (sim) | results/labs_lab2_fsm_morse__tb_e1_fsm.log, results/labs_lab2_fsm_morse__tb_e1_fsm0.log, results/labs_lab2_fsm_morse__tb_e2_fsm_bin.log, results/labs_lab2_fsm_morse__tb_e3_sr.log, results/labs_lab2_fsm_morse__tb_e4_morse.log, results/labs_lab2_fsm_morse__mutation_check.log; results/quartus/lab2_* | Exp1–4 PASS sim, đủ waveform; lint 0 cảnh báo; phá thử Exp1–4 đạt. Quartus A&S (`5CSXFC6D6F31C6`): PASS, có báo cáo State Machines Exp2. RTL Viewer: NOT RUN. Board: NOT RUN (không có kit) |
| Lab 3 FPU 8-bit | labs/lab3_fpu8 | PASS (sim) | results/labs_lab3_fpu8__tb_fpu8.log; results/quartus/lab3_* | T01–T08 + vét cạn 131 072 tổ hợp (0 mismatch); lint 0 cảnh báo; có waveform + phá thử. Quartus A&S (`5CSXFC6D6F31C6`): PASS (0 thanh ghi). RTL Viewer: NOT RUN. Board: NOT RUN (không có kit) |
| Lab 4 → CPU V1 | labs/lab4_cpu_v1 | IN PROGRESS | — | Hoàn thành cục bộ; RTL, TB, log và README đưa lên cùng commit của lab (tag `vN`) |
| Lab 5 → CPU V2 | labs/lab5_cpu_v2 | IN PROGRESS | — | Hoàn thành cục bộ; RTL, TB, log và README đưa lên cùng commit của lab (tag `vN`) |
| Lab 6 → CPU V3 | labs/lab6_cpu_v3 | IN PROGRESS | — | Hoàn thành cục bộ; RTL, TB, log và README đưa lên cùng commit của lab (tag `vN`) |

Ghi chú: CPU phát triển tuần tự qua `labs/lab4_cpu_v1`, `labs/lab5_cpu_v2`, `labs/lab6_cpu_v3` để V1, V2, V3 cùng chạy độc lập trong `scripts/regress.sh` (mốc release dùng git tag trên repo).
