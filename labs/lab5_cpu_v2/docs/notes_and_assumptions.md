# Lab 5: Ghi chú Chương trình TB, Waveform & ASSUMPTION

## Chương trình trong `tb_v2_proc`

| Chương trình | Nội dung | Điểm kiểm chính |
|---|---|---|
| `v1_regress` | `mvi/mv/add/sub` từ bộ nhớ, tràn 9 bit, `mv R5,R7` | `5, 1FE, 8, 0, 1`, địa chỉ lệnh sau `mv R5,R7` |
| `ldst` | `st` rồi `ld` kế tiếp, `Rx = Ry`, ô nạp sẵn `050` | `0AB, 155, 0F0` |
| `mvnz` | Vòng lặp 5 lần Pre-Lab 5; `mvnz` không nhảy và có nhảy | `5, 077, 001` |
| `jump` | `mvi R7,#L`, `mv R7,R2` nhảy qua lệnh bẫy | `011, 022, 033` |
| `boundary` | `ld` tại `000`, `st/ld` tại `1FE`, opcode `111` (NOP) | Khớp `mem[0]`, `15A`, `R4` giữ nguyên sau opcode `111` |
| `rst`, `idle` | Reset giữa chương trình; `Run = 0` trong 30 chu kỳ | `rst` khớp đúng số chu kỳ bản chạy sạch (`139`); `idle` không ghi và không đổi `ADDR` |
| `cross_v1` | Chạy chéo `labs/lab4_cpu_v1/mem/prog_e2.hex`: kiểm `V2_cross_patch_is_mvi_R7` rồi vá `mem[10..11]` (`mvi R7,#0x0FF`) thành `mv R0,R0`, nối `st` đọc `R0..R5` | `3, 100, 8, 1FA, 1FD` + khớp toàn bộ 512 từ với ISS |

Lưu ý white-box ở `tb_v2_system`: dòng kiểm `SYS_ram_07F_boundary` đọc trực tiếp mảng mô phỏng `dut.u_ram.mem[7'h7F]`; nếu thay `ram128x9` bằng IP Catalog (`altsyncram`) thì phải bỏ dòng kiểm này (hoặc kiểm gián tiếp qua `ld` xuất ra `LEDR`).

## Waveform & Thanh ghi Quartus (`5CSXFC6D6F31C6`)

| Hình | Nội dung |
|---|---|
| `docs/wave_v2_proc.png` | V2 `proc` (0–300 ns): thấy rõ `Tstep_Q` (`T0..T5`), `IR[8:0]`, `ADDR`, `DIN`, `BusWires[8:0]`, `R0[8:0]`, `R7/PC[8:0]` và `W` |
| `docs/wave_v2_system.png` | V2 `top_sys` (0–4000 ns): `Run` đồng bộ qua `run_sync`, xung ghi `W` cập nhật `LEDR` tăng dần `0 → 1 → 2` |

Công thức `top_sys` V2 = `135` reg: `R0..R6` (`63`) + `R7/PC` (`9`) + `IR` (`9`) + `A` (`9`) + `G` (`9`) + `Tstep_Q` one-hot (`6`) + `ADDR` (`9`) + `DOUT` (`9`) + `W` (`1`) + `sync2` (`2`) + `LEDR` (`9`).

## ASSUMPTION / OPEN QUESTION

1. **A1 opcode & opcode `111` chưa dùng:** `ld = 100`, `st = 101`, `mvnz = 110`; opcode `111` ở V2 là **NOP** (`T3 → T0`, không ghi thanh ghi/RAM, kiểm trong `prog_boundary`).
2. **A2 port `proc`:** `DIN, Resetn, Clock, Run, DOUT, ADDR, W`.
3. **A3 `mv Rx,R7`:** trả địa chỉ lệnh kế tiếp (Pre-Lab 5).
4. **A4 RAM (lệch đề có chủ đích):** Đề yêu cầu tạo RAM `128 x 9` bằng Quartus IP Catalog, nhưng thiết kế dùng `rtl/ram128x9.sv` để giữ một nguồn RTL thống nhất cho cả Verilator và Quartus. Quartus suy diễn `ram128x9` sang block RAM `altsyncram` `1 152` bit (Warning `276021`), hành vi chốt đồng bộ cạnh lên khớp mô phỏng (`q = mem[addr_q]`).
5. **A5 `led_count.asm` & Pin:** `DELAY = 3` để mô phỏng nhanh; trên kit 50 MHz cần vòng trễ lớn hơn. Chưa gán chân DE10-Standard.
6. **Reset, `mvnz` trước `add/sub` & tên `Resetn`:** reset **bất đồng bộ**, tích cực thấp (`Tstep_Q = T0`, `R7/PC = 0`, `W = 0`); `R0–R6`, `A`, `G`, `IR`, `ADDR`, `DOUT` không reset nên chạy `mvnz` trước `add`/`sub` cho kết quả không xác định. Tên `Resetn` giữ theo đề.
7. **Bảng latency từng lệnh V2** (tham số trong `common/cpu9_tb_harness.svh`: `LAT_FETCH = 3`, `LAT_SHORT = 1`, `LAT_LONG = 3`):
   - `mv`, `mvnz`, opcode `111` (NOP): `LAT_FETCH + LAT_SHORT` = **4 chu kỳ** (`T0..T3`).
   - `mvi`, `add`, `sub`, `ld`, `st`: `LAT_FETCH + LAT_LONG` = **6 chu kỳ** (`T0..T5`).
   - **Vì sao giữ `T5` cho `st` (không phải vì lỗi ghi):** ở `T4`, FSM bật `DOUTin = 1` và `W_D = 1`; cạnh lên cuối `T4` chốt `DOUT = Rx`, `W = 1` trong khi `ADDR` giữ địa chỉ `Ry`. Nếu bỏ `T5` cho `st` đi thẳng `T4 → T0`: ngay ở `T0`, FSM bật tổ hợp `ADDRin = 1`, `Rout = R7`, `W_D = 0`; tại **cạnh lên cuối `T0`**, mọi FF lấy mẫu giá trị cũ trước cạnh lên nên RAM đồng bộ vẫn chốt **`ADDR` cũ (`Ry`)**, `DOUT` (`Rx`), `W = 1` để ghi đúng vào `mem[Ry]`, ngay tại cùng cạnh mà thanh ghi `ADDR` mới nạp `PC` cho chu kỳ sau (kiểm chứng qua mục `EQUIV_CHECK` trong `results/labs_cpu__mutation_check.log` do `scripts/mutation_check_cpu.sh` sinh ra: ca `L5 st bo T5 (T4->T0)` chỉ làm FAIL 8 dòng `*_iss_cycles`, còn toàn bộ 512 từ ISS và `tb_v2_system` vẫn PASS). Giữ `T5` là **lựa chọn thiết kế** nhằm thống nhất mọi lệnh dài dùng 3 bước execute (`T3..T5`), giúp FSM đều và dễ mở rộng `addf`; nếu cần tối ưu tốc độ có thể chuyển riêng `st` xuống 5 chu kỳ.
