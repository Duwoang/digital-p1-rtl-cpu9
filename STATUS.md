# STATUS — P1 Digital RTL Fundamentals & 9-bit Processor

**Quy tắc:** chỉ đổi sang `PASS` khi có file log tương ứng trong `results/` (cột Bằng chứng).
Trạng thái dùng: `PLANNED` → `IN PROGRESS` → `PASS` | `OPEN` (đã làm nhưng chưa đạt, ghi lý do).
Cập nhật lần cuối: 2026-11-20

## Gate (theo tài liệu P1 mục 4.9)

| Gate | Nội dung | Trạng thái | Bằng chứng |
|---|---|---|---|
| G0 | Scope + toolchain: simulator chạy được, kiểm kê đề GV | PASS (toolchain) | results/labs_lab0_smoke__tb_counter4.log |
| G1 | FSM/Datapath: Lab 1–2 | IN PROGRESS (Lab 1 PASS sim; Lab 2 chưa làm) | results/labs_lab1_accum_mult__tb_*.log |
| G2 | RTL methodology: Soda/Laser mini-system | PLANNED | — |
| G3 | CPU V1 (Lab 4): V1-T01..T08 | PLANNED | — |
| G4 | CPU V2 (Lab 5): V2-T01..T09 | PLANNED | — |
| G5 | FPU 8-bit/9-bit (Lab 3): V3 unit tests | PLANNED | — |
| G6 | Tích hợp addf (Lab 6) + regression V1–V3 | PLANNED | — |

## Lab ledger

| Lab | Thư mục | Trạng thái | Bằng chứng | Ghi chú |
|---|---|---|---|---|
| Lab 1 accumulator + multiplier | labs/lab1_accum_mult | PASS (sim) | results/labs_lab1_accum_mult__tb_*.log | RTL Viewer: NOT RUN. Board: NOT RUN (không có kit). Pre-Lab 1: chưa làm. Assumptions: xem README lab |
| Lab 2 FSM / Morse | labs/lab2_… | PLANNED | — | |
| Lab 3 FPU 8-bit | labs/lab3_… | PLANNED | — | |
| Lab 4 → CPU V1 | cpu/ (tag `v1`) | PLANNED | — | |
| Lab 5 → CPU V2 | cpu/ (tag `v2`) | PLANNED | — | |
| Lab 6 → CPU V3 | cpu/ (tag `v3`) | PLANNED | — | |
