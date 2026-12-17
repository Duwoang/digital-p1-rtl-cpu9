# Quartus Prime 18.1: Analysis & Synthesis & Timing (Lab 1–6)

Thiết bị: Cyclone V `5CSXFC6D6F31C6` (DE10-Standard). Chạy `quartus_map` cho Lab 1–6, và chạy thêm Fitter + Timing Analyzer (`quartus_fit`, `quartus_sta`, ràng buộc `CLOCK_50` 20 ns / 50 MHz) cho `top_sys` của Lab 5 và Lab 6.
Tạo lại toàn bộ: `powershell -ExecutionPolicy Bypass -File scripts\quartus_map_all.ps1` (project tạo dưới `%TEMP%\p1_quartus`).

| Lab | Top | State Machine Processing | Thanh ghi | Block mem (bit) | Chân | Kết quả / Timing xấu nhất mọi góc |
|---|---|---|---:|---:|---:|---|
| Lab 1 | `accum8` | Auto | 18 | 0 | 29 | 0 lỗi |
| Lab 1 | `reg_mult8` | Auto | 32 | 0 | 44 | 0 lỗi |
| Lab 1 | `alu8` | Auto | 35 | 0 | 37 | 0 lỗi |
| Lab 2 Exp1 | `fsm_onehot` | Auto | 9 | 0 | 13 | 0 lỗi |
| Lab 2 Exp1 | `fsm_onehot0` | Auto | 9 | 0 | 13 | 0 lỗi |
| Lab 2 Exp2 | `fsm_binary` | User-Encoded | 4 | 0 | 8 | 0 lỗi |
| Lab 2 Exp2 | `fsm_binary` | One-Hot | 8 | 0 | 8 | 0 lỗi |
| Lab 2 Exp3 | `seq_detect_sr` | Auto | 8 | 0 | 12 | 0 lỗi |
| Lab 2 Exp4 | `part4` | Auto | 35 | 0 | 8 | 0 lỗi |
| Lab 3 | `fpu8_addsub` | Auto | 0 | 0 | 27 | 0 lỗi |
| Lab 4 Exp1 | `proc` (V1) | Auto (4-state one-hot) | 103 | 0 | 22 | 0 lỗi |
| Lab 4 Exp2 | `top_e2` (V1) | Auto (4-state one-hot) | 113 | 0 | 14 | 0 lỗi |
| Lab 5 | `top_sys` (V2) | Auto (6-state one-hot) | 135 | 1 152 | 12 | 0 lỗi; `Fmax = 119.69 MHz` (Slow 85C), setup `+11.645 ns` (Slow 85C), hold `+0.155 ns` (Fast 0C) |
| Lab 6 | `fpu9_addsub` | Auto | 0 | 0 | 30 | 0 lỗi |
| Lab 6 | `top_sys` (V3) | Auto (6-state one-hot) | 153 | 1 152 | 12 | 0 lỗi; `Fmax = 58.52 MHz` (Slow 85C), setup `+2.913 ns` (Slow 85C), hold `+0.171 ns` (Fast 0C) |

## Giải thích Warning trong `.map.rpt`

- `18236` (tất cả 15 project): chưa đặt `NUM_PARALLEL_PROCESSORS` trong `.qsf`; không ảnh hưởng thiết kế.
- `10850` (`top_e2`, `top_sys` V2/V3): file `.hex` có ít từ hơn số ô ROM/RAM khai báo (`32` ở ROM, `128` ở RAM); các ô còn lại bằng `0`, vô hại.
- `10230` (`top_e2`, `top_sys` V2/V3): mỗi dòng hex 3 ký tự trong `.hex` được `$readmemh` đọc 12 bit rồi cắt xuống 9 bit (`[8:0]`); vô hại vì mọi từ nạp vào đều `<= 9'h1FF`. Lưu ý `$readmemh` không đọc được định dạng `.mif`; hai cách đúng để hết cảnh báo này là: (1) dùng `$readmemb` với file nhị phân mỗi dòng đúng 9 bit, hoặc (2) bỏ `$readmemh` trong `initial` và dùng synthesis attribute `(* ram_init_file = "...mif" *)` (hoặc IP Catalog) trỏ tới file `.mif`.
- `276021` (`top_sys` V2/V3): `ram128x9` được Quartus suy diễn thành megafunction `altsyncram` một cổng (`1 152` bit block RAM); thông báo giá trị power-up đầu ra RAM khác hành vi thanh ghi rời ban đầu.
- `10030` (`top_e2`): `rom32x9` có kích thước nhỏ (`32 x 9`) nên không suy diễn thành block RAM mà tổng hợp bằng logic.

## Ghi chú kiến trúc & Timing

- **Lab 1–3:** `accum8` = `a_q` 8 + `s_q` 8 + `c_q` + `v_q`; `reg_mult8` = 8 + 8 + 16; `alu8` = 8 + 8 + `sel_q` 3 + 16; `seq_detect_sr` = 4 + 4; `fpu8_addsub` thuần tổ hợp (0 reg).
- **Lab 2 Exp1 (`fsm_onehot`, `fsm_onehot0`):** đã đổi `dff` → `dff_r` để tránh trùng primitive `DFF` của Quartus (không còn Warning 12018); tổng hợp 9 thanh ghi.
- **Lab 2 Exp2, State Machines:** `User-Encoded` giữ mã Table 3 (`A=0000` … `I=1000`); `One-Hot` tái mã hóa theo one-hot sửa đổi (8 FF + `state.A` đảo).
- **Lab 2 Exp4 (`part4`):** Auto tái mã hóa `state` sang one-hot 4-bit và bỏ `data[3]` (luôn 0) → 35 = `state` 4 + `data` 3 + `size` 3 + counter 25-bit.
- **Lab 4–6, State Machines & công thức thanh ghi:** Quartus nhận ra FSM `Tstep_Q` trong `proc` và tái mã hóa sang one-hot (bit `T0` đảo nên reset về all-zero): `4` FF (`T0..T3`) ở V1, `6` FF (`T0..T5`) ở V2 và V3:
  - V1 `proc`: `R0..R7` (72) + `IR` (9) + `A` (9) + `G` (9) + `Tstep_Q` (4) = **103**. `top_e2`: 103 + `counter5` (5) + `rom32x9 addr_q` (5) = **113**.
  - V2 `top_sys`: `R0..R6` (63) + `R7/PC` (9) + `IR` (9) + `A` (9) + `G` (9) + `Tstep_Q` (6) + `ADDR` (9) + `DOUT` (9) + `W` (1) + `sync2` (2) + `LEDR` (9) = **135**.
  - V3 `top_sys`: V2 (`135`) + `AF` (9) + `GF` (9) = **153**.
- **Unconstrained Paths (`top_sys` V2 & V3 `.sta.rpt`):** `2` ngõ vào (`Resetn`, `Run`; 29 path) và `9` ngõ ra (`LEDR[8:0]`; 9 path) chưa đặt constraint I/O delay hoặc false path trong `top_sys.sdc`.
- **Đường găng Lab 6 (`lab6_top_sys__critical_path.txt`):** Khi thêm `fpu9_addsub`, `Fmax` giảm từ `119.69 MHz` (V2) xuống `58.52 MHz` (V3). Đường găng dài nhất (Slow 1100mV 85C) đi từ `proc:u_proc|regn:u_ir|Q[4]` → giải mã `decY` / `Rout` → `BusWires` → logic tổ hợp `fpu9_addsub` → `proc:u_proc|regn:u_gf|Q[8]` (`Data Delay = 16.823 ns`, `Setup Slack = +2.913 ns`).
- **RTL Viewer:** chưa chụp ảnh từ GUI; chạy `scripts/quartus_map_all.ps1` rồi mở `.qpf` trong `%TEMP%\p1_quartus\` bằng Quartus Prime → **Tools → Netlist Viewers → RTL Viewer**.
