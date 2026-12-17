# Lab 4: Ghi chú Waveform, Thanh ghi Quartus & ASSUMPTION

## Waveform

| Hình | Nội dung |
|---|---|
| `docs/wave_v1_proc.png` | Exp1 `proc` (0–220 ns): chuỗi Figure 2 (`mvi R0,#5` → `mv R1,R0` → `add R0,R1` → `sub R0,R0`), thấy rõ `Tstep_Q` (`T0..T3`), `BusWires` (`005`, `00A`, `000`) và xung `Done` |
| `docs/wave_v1_system.png` | Exp2 `top_e2` (0–250 ns): hai clock `MClock` và `PClock`, `counter5` tăng `addr`, `rom_data` xuất mã lệnh và `Done` bật đúng nhịp ở cuối mỗi lệnh |

## Khớp số thanh ghi Quartus (`5CSXFC6D6F31C6`)

- `proc` (`103` reg) = `R0..R7` (`8 × 9 = 72`) + `IR` (`9`) + `A` (`9`) + `G` (`9`) + FSM `Tstep_Q` tái mã hóa one-hot (`4`).
- `top_e2` (`113` reg) = `proc` (`103`) + `counter5` (`5`) + `rom32x9 addr_q` (`5`).

## ASSUMPTION / OPEN QUESTION

1. **A1 skeleton của đề:** sửa cú pháp port list dùng `;`, `always_comb @(...)`, khai báo trùng `reg`. `IR` dùng `[8:0]` nên opcode là `IR[8:6]`, `X = IR[5:3]`, `Y = IR[2:0]`.
2. **A2 `dec3to8`:** đổi vector `[0:7]` thành `[7:0]` (tránh cảnh báo `ASCRANGE` của Verilator), giữ nguyên ánh xạ `Y[i] = Ri`.
3. **A3 Exp2 (TB):** `counter5` reset về `0`; mỗi cạnh lên `MClock` vừa chốt `addr_q` vừa tăng `Q`, nên sau *k* xung `MClock` thì `DIN = rom[k-1]`.
4. **A4 ROM:** Pre-Lab 4 ghi lẫn "32 four-bit words" và "32 x 9"; chọn `32 x 9` theo Lab 4 Figure 4.
5. **A5 Opcode không dùng (`100..111`):** xem là **NOP và bật `Done = 1` ở `T1`** (không bật `Rin`/`Ain`/`Gin`) rồi trở về `T0`, tránh treo mạch ngoài nếu có logic đợi `Done`. Đã kiểm trong `tb_e1_proc`.
6. **A6 Reset & tên `Resetn`:** `Tstep_Q` reset **bất đồng bộ**, tích cực thấp (`negedge Resetn`, về `T0`); `R0–R7`, `A`, `G`, `IR` không reset. Tên `Resetn` giữ theo port của đề (ngoại lệ so với `rst_n`).
7. **A7 `Done`:** tín hiệu tổ hợp theo state (Moore). TB lấy mẫu ở cạnh xuống `Clock`.
