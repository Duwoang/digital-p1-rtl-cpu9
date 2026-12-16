# Quartus Prime 18.1: Analysis & Synthesis (Lab 1–3)

Thiết bị: Cyclone V `5CSXFC6D6F31C6` (DE10-Standard). Chỉ chạy `quartus_map` (Analysis & Synthesis); không chạy Fitter, TimeQuest hay nạp board.
Tạo lại: `powershell -ExecutionPolicy Bypass -File scripts\quartus_map_all.ps1` (script do công cụ AI soạn, chạy trên máy cá nhân).

| Lab | Top | State Machine Processing | Thanh ghi | ALUT (logic) | Chân | Kết quả |
|---|---|---|---:|---:|---:|---|
| Lab 1 | `accum8` | Auto | 18 | 19 | 29 | 0 lỗi |
| Lab 1 | `reg_mult8` | Auto | 32 | 141 | 44 | 0 lỗi |
| Lab 1 | `alu8` | Auto | 35 | 180 | 37 | 0 lỗi |
| Lab 2 Exp1 | `fsm_onehot` | Auto | 9 | 12 | 13 | 0 lỗi |
| Lab 2 Exp1 | `fsm_onehot0` | Auto | 9 | 11 | 13 | 0 lỗi |
| Lab 2 Exp2 | `fsm_binary` | User-Encoded | 4 | 5 | 8 | 0 lỗi |
| Lab 2 Exp2 | `fsm_binary` | One-Hot | 8 | 12 | 8 | 0 lỗi |
| Lab 2 Exp3 | `seq_detect_sr` | Auto | 8 | 10 | 12 | 0 lỗi |
| Lab 2 Exp4 | `part4` | Auto | 35 | 48 | 8 | 0 lỗi |
| Lab 3 | `fpu8_addsub` | Auto | 0 | 65 | 27 | 0 lỗi |

Mọi project còn Warning 18236 (chưa đặt số luồng CPU), không liên quan thiết kế.

## Ghi chú

- **Số thanh ghi khớp RTL:** `accum8` = `a_q` 8 + `s_q` 8 + `c_q` + `v_q`; `reg_mult8` = 8 + 8 + 16; `alu8` = 8 + 8 + `sel_q` 3 + 16; `seq_detect_sr` = 4 + 4.
- **Exp1 (`fsm_onehot`, `fsm_onehot0`):** đã đổi tên module `dff` → `dff_r` (`labs/lab2_fsm_morse/rtl/dff_r.sv`) để tránh trùng tên primitive `DFF` của Quartus (không còn Warning 12018); cả hai đều tổng hợp 9 thanh ghi.
- **Exp2, State Machines:** `User-Encoded` giữ đúng mã Table 3 (`A=0000` … `I=1000`). `One-Hot`: Quartus mã hóa lại theo kiểu one-hot sửa đổi giống Table 2 của Exp1 (A = toàn 0, bit `state.A` = 1 ở mọi trạng thái khác A); `state.A` bị bỏ vì không còn dùng (Lost fanout), còn 8 thanh ghi.
- **Exp4 (`part4`):** chế độ Auto mã hóa lại `state` (2 bit trong RTL) thành one-hot 4 bit. `data[3]` bị bỏ (Stuck at GND) vì bit 3 của mọi mã Morse A–H đều bằng 0. 35 = `state` 4 + `data` 3 + `size` 3 + bộ đếm 25 bit (`HALF_SEC` = 25 000 000).
- **Lab 3:** 0 thanh ghi và không có cảnh báo latch: mạch thuần tổ hợp như thiết kế.
- **RTL Viewer:** chưa chụp (công cụ GUI). Xem cách mở ở cuối `scripts/quartus_map_all.ps1`.
