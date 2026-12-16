# Lab 2: FSM sequence detector + Morse encoder

Trạng thái: **PASS (sim).** Exp1–4 đều có log trong `results/`.

- **Spec**
  - **Exp1** (Table 1 và Table 2): vào `w`, ra `z`. `z = 1` khi nhận 4 bit 0 hoặc 4 bit 1 liên tiếp, cho phép overlap (5 bit giống nhau cho `z = 1` sau xung thứ 4 và thứ 5). FSM Moore 9 trạng thái A–I (Figure 2 của đề), A là trạng thái đầu. Reset **đồng bộ**, tích cực thấp. Hai mã hóa: one-hot Table 1 (`y8..y0`, A = `000000001`) và one-hot sửa đổi Table 2 (A = toàn 0). Phương trình: [docs/equations.md](docs/equations.md).
  - **Exp2**: cùng FSM, mã nhị phân 4 bit (Table 3 của Lab: A = `0000` … H = `0111`, I = `1000`), mô tả bằng `enum` + `always_ff` + `always_comb`. Hành vi `z` giống hệt Exp1.
  - **Exp3**: detector bằng hai thanh ghi dịch 4 bit (một cho 1s, một cho 0s) và mạch tổ hợp ra `z`. Hành vi `z` giống hệt Exp1, kể cả ngay sau reset.
  - **Exp4**: Morse encoder cho 8 chữ cái đầu (bảng Pre-Lab Ex5: dot = 0, dash = 1, phát LSB trước). Nhấn KEY1 thì phát chữ chọn bởi SW2–0; dot sáng LEDR0, dash sáng LEDR1, mỗi xung sáng 0,5 s; KEY0 reset bất đồng bộ.
- **Nguồn:** đề Lab 2 và Pre-Lab 2. Tự làm: suy phương trình Exp1, viết RTL Exp1–4 (Exp2–4 chỉnh tên cổng và hành vi cho khớp testbench), chạy mô phỏng, phá thử, các lựa chọn ASSUMPTION, trả lời câu hỏi của đề.
- **Hỗ trợ AI:** viết testbench (`tb_e1_fsm`, `tb_e1_fsm0`, `tb_e2_fsm_bin`, `tb_e3_sr`, `tb_e4_morse`); vẽ sơ đồ (`docs/diagram_*.png`) script vẽ waveform (`scripts/vcd2png.py`) và script chạy Quartus (`scripts/quartus_map_all.ps1`).
- **Chạy** (WSL, từ gốc repo): `make sim D=labs/lab2_fsm_morse T=<tb>` với `<tb>` ∈ `tb_e1_fsm`, `tb_e1_fsm0`, `tb_e2_fsm_bin`, `tb_e3_sr`, `tb_e4_morse`; thêm `WAVE=1` để xuất `wave.vcd`. Lint: `make lint D=labs/lab2_fsm_morse`.

## Cấu trúc file

| Exp | RTL | Testbench | Sơ đồ |
|---|---|---|---|
| 1 (Table 1) | `rtl/fsm_onehot.sv`, `rtl/dff_r.sv`, `rtl/part1.sv` (ghép chân board) | `tb/tb_e1_fsm.sv` | `docs/diagram_e1_table1.png` |
| 1 bước 5 (Table 2) | `rtl/fsm_onehot0.sv` | `tb/tb_e1_fsm0.sv` | `docs/diagram_e1_table2.png` |
| 2 | `rtl/fsm_binary.sv` | `tb/tb_e2_fsm_bin.sv` | `docs/diagram_e2_fsm.png` |
| 3 | `rtl/shift_reg4.sv`, `rtl/seq_detect_sr.sv` | `tb/tb_e3_sr.sv` | `docs/diagram_e3.png` |
| 4 | `rtl/part4.sv`, `rtl/modulo_counter.sv` | `tb/tb_e4_morse.sv` | `docs/diagram_e4_fsm.png`, `docs/diagram_e4_datapath.png` |

Sơ đồ vẽ bằng TikZ/CircuiTikZ, nguồn ở `docs/diagrams_src/` (cách build: xem README trong đó).

## Testbench làm gì

| TB | Kiểm gì | Model tham chiếu |
|---|---|---|
| `tb_e1_fsm`, `tb_e1_fsm0`, `tb_e2_fsm_bin` | `y` (mã trạng thái) và `z`: ca tính tay T01–T08 + 20 000 chu kỳ ngẫu nhiên | đếm độ dài chuỗi bit giống nhau (bão hòa ở 4), không dùng bảng chuyển trạng thái |
| `tb_e3_sr` | `z` giống Exp1 kể cả ngay sau reset; `q1`, `q0` bằng 4 bit `w` gần nhất (sau ≥ 4 xung không reset) | như trên |
| `tb_e4_morse` | Ở mức chân LEDR: đủ 8 chữ A–H (số xung, dot/dash, thứ tự LSB trước), mỗi xung sáng và mỗi khoảng tắt đúng `HALF_SEC` chu kỳ, không sáng cả hai LED, đổi SW sau khi nhấn không ảnh hưởng, KEY0 tắt LED ngay (async) | bảng Pre-Lab Ex5 viết lại trong TB |

`tb_e1_fsm`, `tb_e1_fsm0`, `tb_e2_fsm_bin` dùng chung kịch bản và model trong `common/fsm9_tb_body.svh`; mỗi file chỉ khai báo DUT và bảng mã trạng thái (Table 1, Table 2, Table 3 của đề).

`tb_e4_morse` không nhìn tên trạng thái nên không phụ thuộc cách vẽ FSM; sim dùng `HALF_SEC = 4`.

## Kết quả (mô phỏng Verilator 5.020)

Chỉ đổi ô "Kết quả" sang PASS khi đã có file log tương ứng trong `results/`.

| Hạng mục | Testbench | Kết quả | Bằng chứng |
|---|---|---|---|
| Exp1 one-hot Table 1 | `tb_e1_fsm` | PASS | `results/labs_lab2_fsm_morse__tb_e1_fsm.log` |
| Exp1 one-hot Table 2 (reset toàn 0) | `tb_e1_fsm0` | PASS | `results/labs_lab2_fsm_morse__tb_e1_fsm0.log` |
| Exp2 nhị phân + enum | `tb_e2_fsm_bin` | PASS (T01–T09, 7950/20000 chu kỳ `z=1`) | `results/labs_lab2_fsm_morse__tb_e2_fsm_bin.log` |
| Exp3 hai thanh ghi dịch | `tb_e3_sr` | PASS (T01–T08, 7950/20000 chu kỳ `z=1`) | `results/labs_lab2_fsm_morse__tb_e3_sr.log` |
| Exp4 Morse | `tb_e4_morse` | PASS (T01–T12, đủ 8 chữ A–H + async reset) | `results/labs_lab2_fsm_morse__tb_e4_morse.log` |
| Lint toàn bộ `rtl/` | `make lint D=labs/lab2_fsm_morse` | PASS (`-Wall`, 0 cảnh báo) | `results/labs_lab2_fsm_morse__lint.log` |
| Kiểm tra testbench bắt được lỗi, Exp1 | `tb_e1_fsm`, `tb_e1_fsm0` | DONE: 4 đột biến trên bản sao tạm (bỏ `y[4]` khỏi `d[4]`; bỏ `resetn` khỏi `d[2]`; đổi `~y[0]` thành `y[0]` ở `d[5]` của Table 2; `z = y[4]` ở Table 2), cả 4 đều làm testbench FAIL | `results/labs_lab2_fsm_morse__mutation_check.log`; chạy lại: `bash scripts/mutation_check_lab2.sh` |
| Kiểm tra testbench bắt được lỗi, Exp2–4 | `tb_e2_fsm_bin`, `tb_e3_sr`, `tb_e4_morse` | DONE (trên bản sao tạm): Exp2 bỏ `state == I` khỏi `z` → 3904 dòng FAIL; Exp3 đổi reset `u_sr0` về `4'b0000` → 761 dòng FAIL (`T01_reset_z0`); Exp4 đổi `size <= 3'd1` thành `size == 3'd0` → 10 dòng FAIL (`T02_A_dot_dash` phát 3 xung thay vì 2) | — |
| Waveform | | Exp1–4 DONE | `docs/wave_e*.png` |
| Tổng hợp Quartus 18.1 (Analysis & Synthesis, Cyclone V `5CSEMA5F31C6`) | — | PASS, 0 lỗi: `fsm_onehot`/`fsm_onehot0` 9 thanh ghi; `fsm_binary` 4 (User-Encoded) / 8 (One-Hot); `seq_detect_sr` 8; `part4` 35. Xem ghi chú Quartus bên dưới | `results/quartus/lab2_*.map.summary`, `results/quartus/README.md` |
| Báo cáo State Machines (Exp2) | — | DONE, xem mục Câu hỏi của đề | `results/quartus/lab2_fsm_bin_*.map.rpt` |
| RTL Viewer (Quartus) | | NOT RUN (chưa chụp ảnh netlist) | |
| Nạp FPGA, quan sát LED | | NOT RUN (không có board) | |

Ghi chú Quartus:
- `fsm_onehot`, `fsm_onehot0`: đã đổi tên module `dff` → `dff_r` (`rtl/dff_r.sv`) để tránh trùng tên primitive `DFF` của Quartus (hết Warning 12018); cả hai đều tổng hợp đúng 9 thanh ghi.
- `part4`: Quartus (chế độ Auto) mã hóa lại `state` thành one-hot 4 bit và bỏ `data[3]` vì bit 3 của mọi mã Morse A–H đều bằng 0. 35 thanh ghi = `state` 4 + `data` 3 + `size` 3 + bộ đếm 25 bit.

Ghi chú Exp1–3: hai bản Exp1 (Table 1 và Table 2), Exp2 và Exp3 đều dùng chung stimulus ngẫu nhiên và có cùng hành vi nên đều cho `z = 1` trong 7950/20000 chu kỳ.

## Câu hỏi của đề

- **Exp2, mã hóa:** One-hot (Exp1) dùng **9 flip-flop** (mỗi trạng thái 1 bit, nhận ra một trạng thái chỉ cần đọc 1 bit); mã nhị phân 4 bit (Exp2) dùng **4 flip-flop** (tiết kiệm thanh ghi, nhưng nhận ra một trạng thái phải so cả 4 bit và có 7 mã thừa `1001..1111` cần `default: next = A`). Báo cáo State Machines (Quartus 18.1, Cyclone V `5CSEMA5F31C6`): `User-Encoded` giữ đúng mã Table 3, **4 thanh ghi, 5 ALUT**; `One-Hot` được Quartus mã hóa lại đúng kiểu one-hot sửa đổi như Table 2 của Exp1 (A = toàn 0, bit `state.A` = 1 ở mọi trạng thái khác A), bit `state.A` bị bỏ vì không dùng tới, còn **8 thanh ghi, 12 ALUT**. Ở FSM nhỏ này mã nhị phân ít cả thanh ghi lẫn logic; lợi thế của one-hot (giải mã trạng thái chỉ cần 1 bit, ít tầng logic) rõ hơn khi FSM lớn hoặc cần chạy nhanh.
- **Exp3, một thanh ghi dịch có đủ không?** **Có.** Chỉ cần **1 thanh ghi dịch 4 bit** lưu 4 bit `w` gần nhất (`q[3:0]`), kết hợp bộ đếm/cờ `valid` (hoặc 2 flip-flop đếm đủ 4 chu kỳ sau reset) để chặn `z = 1` trước khi nhận đủ 4 bit đầu tiên; khi đã đủ 4 bit thì `z = (&q) | (~|q)` (tất cả bằng 1 hoặc tất cả bằng 0). Dùng 2 thanh ghi như Figure 4 giúp loại bỏ bộ đếm `valid` bằng cách reset hai thanh ghi về hai giá trị ngược pha (`0000` và `1111`).

## Waveform

Exp1: chụp từ GTKWave. Exp2–4: vẽ từ VCD (`make sim ... WAVE=1`) bằng `scripts/vcd2png.py`; tạo lại bằng `bash scripts/make_waves.sh`. Đã đối chiếu từng xung với kỳ vọng trong testbench.

| Hình | Nội dung |
|---|---|
| `docs/wave_e1_table1.png` | Exp1 Table 1 (0–210 ns): reset đồng bộ đưa `y` về A (`001`) ở xung đầu; 5 bit 0 đi B→C→D→E với `z=1` ở E trong 2 chu kỳ (overlap); 5 bit 1 đi F→G→H→I với `z=1` ở I trong 2 chu kỳ; ngắt chuỗi I→B→F→G→B, D→F. Nhãn `+` ở 0–5 ns là GTKWave rút gọn nhãn của đoạn hẹp (`y=000`) |
| `docs/wave_e1_table2.png` | Exp1 Table 2 (0–130 ns): 5 bit 0 đi B→C→D→E với `z=1` ở E trong 2 chu kỳ, rồi 5 bit 1 đi F→G→H→I với `z=1` ở I trong 2 chu kỳ; sau đó I→B→F→G→B. Mã A (`000000000`) trùng giá trị khởi tạo của simulator nên đoạn đầu không thấy reset; xem ảnh reset |
| `docs/wave_e1_table2_reset.png` | Exp1 Table 2 (khoảng 190–310 ns): đang ở E (`011`, `z=1`), `resetn` xuống ở 280 ns nhưng `y` chỉ về A (`000`) ở xung 285 ns (reset đồng bộ); sau reset đếm lại B→C (`003`, `005`) |
| `docs/wave_e2.png` | Exp2 (`fsm_binary`, 0–180 ns): reset đồng bộ về `0000` (A); 5 bit 0 đi `0001..0100` (B→C→D→E) với `z=1` ở `0100` trong 2 chu kỳ; 5 bit 1 đi `0101..1000` (F→G→H→I) với `z=1` ở `1000` trong 2 chu kỳ; sau đó I→B→F→G→B |
| `docs/wave_e3.png` | Exp3 (`seq_detect_sr`, 0–180 ns): sau reset `q1=0000`, `q0=1111` nên `z=0`; sau 4 bit `0` liên tiếp `q0=0000` làm `z=1` (2 chu kỳ); sau 4 bit `1` liên tiếp `q1=1111` làm `z=1` (2 chu kỳ). Đoạn 0–5 ns `z=1` là trước cạnh clock đầu tiên: thanh ghi còn giá trị khởi tạo 0 của simulator, reset chưa có tác dụng |
| `docs/wave_e4.png` | Exp4 (`part4`, 250–500 ns, `SW=000` chữ A): nhấn `KEY[1]=0` ở 270–290 ns → `state` chuyển `IDLE → WAIT`, nạp `data=0010`, `size=2`; tại `tick` phát xung dot (`LEDR=01`) 4 chu kỳ, tắt (`OFF`, `LEDR=00`) 4 chu kỳ, dịch `data=0001`, `size=1`, phát xung dash (`LEDR=10`) 4 chu kỳ rồi về `IDLE` |

Ảnh reset giữa chừng chỉ chụp cho Table 2; Table 1, Exp2 và Exp3 có cùng hành vi reset đồng bộ, được kiểm bằng T06 và T08 trong các testbench tương ứng (log trong `results/`).

## ASSUMPTION / OPEN QUESTION

1. **Reset:** theo Lab, Exp1–3 dùng SW0 là reset đồng bộ, tích cực thấp; Exp4 dùng KEY0 reset bất đồng bộ. Skeleton của Pre-Lab Ex2 dùng `posedge rst` (bất đồng bộ, tích cực cao): không theo, vì đề Lab hiện hành rõ hơn.
2. **Đánh số bảng:** bảng nhị phân là "Table 2" trong Pre-Lab nhưng là "Table 3" trong Lab.
3. **Tên bit:** `y0 = A, ..., y8 = I`; `LEDR8..LEDR0 = y8..y0`, `LEDR9 = z`.
4. **Thanh ghi dịch (Figure 3):** hình vẽ chân clear tích cực thấp tách khỏi clock; Exp3 bảo dùng "cùng công tắc" như Exp1, nên chọn reset đồng bộ.
5. **Exp3, reset hai thanh ghi:** nếu thanh ghi "0s" reset về `0000` thì `z` lên 1 ngay sau reset, khác Exp1. Đã chọn: thanh ghi "1s" (`u_sr1`) reset về `4'b0000`, thanh ghi "0s" (`u_sr0`) reset về `4'b1111`, `z = (&q1) | (~|q0)`. `tb_e3_sr` kiểm điều này (T01, T02a, T07).
6. **Exp4, điểm dừng:** phát đủ `morse_length` ký hiệu rồi về nghỉ (chữ E phát 1 xung). Hiểu "đến khi size bằng 1" là: ký hiệu đang phát khi `size == 1` là ký hiệu cuối (`size <= 3'd1` thì chuyển về `IDLE`). `tb_e4_morse` kiểm số xung của cả 8 chữ.
7. **Exp4, thời gian:** dot → LEDR0, dash → LEDR1 theo Lab (Pre-Lab cũ ghi LEDR/LEDG). Mỗi xung sáng 0,5 s rồi tắt 0,5 s (chu kỳ 1 s); `data`/`size` cập nhật khi kết thúc pha `ON` (trước khi sang `OFF`). `HALF_SEC` là tham số (board 25 000 000, sim 4).
8. Đề ghi "VHDL" ở vài chỗ trong khi code là SystemVerilog; dùng SystemVerilog.
9. **Exp4, nút KEY1:** bắt mức (`start = ~KEY[1]`, tích cực thấp): trong trạng thái `IDLE`, nếu `start = 1` thì nạp `morse_code`/`morse_length` và chuyển `WAIT`; giữ nút lâu sau khi phát xong thì sẽ phát lại chữ hiện tại. Đổi SW sau khi nhấn không đổi chữ đang phát (mã đã nạp vào thanh ghi dịch).

## Giới hạn

- Chỉ mô phỏng chức năng RTL (Verilator); không có timing, không có kết quả trên phần cứng.
- Ca tính tay (T01–T08) là bằng chứng độc lập bên cạnh model tham chiếu trong testbench.
- Exp4 chỉ kiểm ở mức chân LEDR với `HALF_SEC` nhỏ; không kiểm dội phím (debounce) và không kiểm thời gian thật 0,5 s trên board.
