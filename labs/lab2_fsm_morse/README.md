# Lab 2: FSM sequence detector + Morse encoder

Trạng thái: **IN PROGRESS.** Exp1 đã PASS (mô phỏng); Exp2–4 chưa làm. Mọi kết quả PASS đều có log trong `results/`.

- **Spec**
  - **Exp1** (Table 1 và Table 2): vào `w`, ra `z`. `z = 1` khi nhận 4 bit 0 hoặc 4 bit 1 liên tiếp, cho phép overlap (5 bit giống nhau cho `z = 1` sau xung thứ 4 và thứ 5). FSM Moore 9 trạng thái A–I (Figure 2 của đề), A là trạng thái đầu. Reset **đồng bộ**, tích cực thấp. Hai mã hóa: one-hot Table 1 (`y8..y0`, A = `000000001`) và one-hot sửa đổi Table 2 (A = toàn 0). Phương trình: [docs/equations.md](docs/equations.md).
  - **Exp2**: cùng FSM, mã nhị phân 4 bit (Table 3 của Lab), mô tả bằng `enum` + `always_ff` + `always_comb`. Quartus: so sánh User-Encoded và One-Hot trong báo cáo State Machines.
  - **Exp3**: detector bằng hai thanh ghi dịch 4 bit (một cho 1s, một cho 0s) và mạch tổ hợp ra `z`. Câu hỏi của đề: dùng một thanh ghi có đủ không?
  - **Exp4**: Morse encoder cho 8 chữ cái đầu bằng FSM; dot = 0 sáng LEDR0, dash = 1 sáng LEDR1; mỗi LED sáng 0,5 s; KEY1 bắt đầu, KEY0 reset bất đồng bộ.
- **Nguồn:** đề Lab 2 và Pre-Lab 2. Phương trình và RTL Exp1 tự suy, tự viết, tự chạy và phá thử.
- **Hỗ trợ AI:** khung RTL (`fsm_binary`, Exp3, Exp4), testbench Exp1/Exp2 và sơ đồ mạch Exp1 (`docs/diagram_e1_table*.png`) do công cụ AI soạn; bản đã điền RTL Exp1 do tự viết, testbench đã tự đọc, chạy và phá thử.
- **Chạy** (WSL, từ gốc repo): `make sim D=labs/lab2_fsm_morse T=<tb>` với `<tb>` ∈ `tb_e1_fsm`, `tb_e1_fsm0` (`tb_e2_fsm_bin` chỉ thêm vào repo khi Exp2 PASS); thêm `WAVE=1` để xuất `wave.vcd`. Lint: `make lint D=labs/lab2_fsm_morse`.

## Cấu trúc file

| Exp | RTL | Testbench |
|---|---|---|
| 1 (Table 1) | `rtl/fsm_onehot.sv`, `rtl/dff.sv`, `rtl/part1.sv` (ghép chân board) | `tb/tb_e1_fsm.sv` |
| 1 bước 5 (Table 2) | `rtl/fsm_onehot0.sv` | `tb/tb_e1_fsm0.sv` |
| 2 | `rtl/fsm_binary.sv` (khung) | `tb/tb_e2_fsm_bin.sv` (giữ ở máy, chưa commit) |
| 3 | `rtl/shift_reg4.sv`, `rtl/seq_detect_sr.sv` | chưa soạn |
| 4 | `rtl/part4.sv`, `rtl/modulo_counter.sv` | chưa soạn |

`fsm_onehot.sv` và `fsm_onehot0.sv` đã điền; `fsm_binary.sv`, Exp3, Exp4 còn ở dạng khung (`TODO`). Testbench của phần chưa điền chỉ commit khi RTL tương ứng đã `ALL PASS`, để `make regress` luôn toàn PASS; chỉ commit log vào `results/` khi đã `ALL PASS`.

Sơ đồ mạch Exp1 (9 flip-flop + cổng, vẽ theo [docs/equations.md](docs/equations.md)): [Table 1](docs/diagram_e1_table1.png), [Table 2](docs/diagram_e1_table2.png) (đánh dấu 3 hàng đổi so với Table 1).

## Kết quả (mô phỏng Verilator)

| Hạng mục | Testbench | Kết quả | Bằng chứng |
|---|---|---|---|
| Exp1 one-hot Table 1 | `tb_e1_fsm` | PASS | `results/labs_lab2_fsm_morse__tb_e1_fsm.log` |
| Exp1 one-hot Table 2 (reset toàn 0) | `tb_e1_fsm0` | PASS | `results/labs_lab2_fsm_morse__tb_e1_fsm0.log` |
| Exp2 nhị phân + enum | `tb_e2_fsm_bin` (chưa commit) | chưa chạy | |
| Exp3 hai thanh ghi dịch | chưa có | PLANNED | |
| Exp4 Morse | chưa có | PLANNED | |
| Lint (Exp1: `dff`, `fsm_onehot`, `fsm_onehot0`) | — | PASS (Verilator 5.020, không có cảnh báo) | lệnh: `verilator --lint-only -Wall -Wno-MULTITOP labs/lab2_fsm_morse/rtl/dff.sv labs/lab2_fsm_morse/rtl/fsm_onehot.sv labs/lab2_fsm_morse/rtl/fsm_onehot0.sv`; `make lint` chưa dùng được vì quét cả khung chưa điền |
| Kiểm tra testbench bắt được lỗi (cố ý phá RTL) | `tb_e1_fsm`, `tb_e1_fsm0` | DONE: 4 đột biến trên bản sao tạm (bỏ `y[4]` khỏi `d[4]`; bỏ `resetn` khỏi `d[2]`; đổi `~y[0]` thành `y[0]` ở `d[5]` của Table 2; `z = y[4]` ở Table 2), cả 4 đều làm testbench FAIL; RTL gốc không bị sửa | `results/labs_lab2_fsm_morse__mutation_check.log`; chạy lại: `bash scripts/mutation_check_lab2.sh` |
| Waveform Exp1 | | DONE (xem mục Waveform) | `docs/wave_e1_*.png` |
| RTL Viewer / báo cáo State Machines (Quartus) | | NOT RUN | |
| Nạp FPGA, quan sát LED | | NOT RUN (không có board) | |

Ghi chú Exp1: hai bản (Table 1 và Table 2) cho cùng số chu kỳ `z = 1` (7950/20000) vì dùng chung stimulus ngẫu nhiên và có cùng hành vi; chỉ khác mã trạng thái.

## Waveform

Chụp từ GTKWave (`make sim ... WAVE=1`), đã đối chiếu từng xung với kỳ vọng trong testbench.

| Hình | Nội dung |
|---|---|
| `docs/wave_e1_table1.png` | Exp1 Table 1 (0–210 ns): reset đồng bộ đưa `y` về A (`001`) ở xung đầu; 5 bit 0 đi B→C→D→E với `z=1` ở E trong 2 chu kỳ (overlap); 5 bit 1 đi F→G→H→I với `z=1` ở I trong 2 chu kỳ; ngắt chuỗi I→B→F→G→B, D→F. Nhãn `+` ở 0–5 ns là GTKWave rút gọn nhãn của đoạn hẹp (`y=000`) |
| `docs/wave_e1_table2.png` | Exp1 Table 2 (0–130 ns): 5 bit 0 đi B→C→D→E với `z=1` ở E trong 2 chu kỳ, rồi 5 bit 1 đi F→G→H→I với `z=1` ở I trong 2 chu kỳ; sau đó I→B→F→G→B. Mã A (`000000000`) trùng giá trị khởi tạo của simulator nên đoạn đầu không thấy reset; xem ảnh reset |
| `docs/wave_e1_table2_transitions.png` | Exp1 Table 2 (khoảng 90–290 ns): I→B→F→G→B, ngắt chuỗi 0 ở D (D→F), E→F; `z=1` đúng 1 chu kỳ ở E khi không có overlap |
| `docs/wave_e1_table2_reset.png` | Exp1 Table 2 (khoảng 190–310 ns): đang ở E (`011`, `z=1`), `resetn` xuống ở 280 ns nhưng `y` chỉ về A (`000`) ở xung 285 ns (reset đồng bộ); sau reset đếm lại B→C (`003`, `005`) |

Ảnh reset giữa chừng chỉ chụp cho Table 2; Table 1 có cùng hành vi, được kiểm bằng T06 và T08 của `tb_e1_fsm` (log trong `results/`).

## ASSUMPTION / OPEN QUESTION

1. **Reset:** theo Lab, Exp1–3 dùng SW0 là reset đồng bộ, tích cực thấp; Exp4 dùng KEY0 reset bất đồng bộ. Skeleton của Pre-Lab Ex2 dùng `posedge rst` (bất đồng bộ, tích cực cao): không theo, vì đề Lab hiện hành rõ hơn.
2. **Đánh số bảng:** bảng nhị phân là "Table 2" trong Pre-Lab nhưng là "Table 3" trong Lab.
3. **Tên bit:** `y0 = A, ..., y8 = I`; `LEDR8..LEDR0 = y8..y0`, `LEDR9 = z`.
4. **Thanh ghi dịch (Figure 3):** hình vẽ chân clear tích cực thấp tách khỏi clock; Exp3 bảo dùng "cùng công tắc" như Exp1, nên chọn reset đồng bộ. Ghi lại nếu đổi.
5. **Exp3, OPEN:** thanh ghi dịch "0s" reset về `0000` thì `z` lên 1 ngay sau reset (khác FSM Exp1/2). Cần chọn cách xử lý trước khi so sánh Exp3 với Exp1/2.
6. **Exp4, OPEN:** "tiếp tục đến khi size bằng 1" là phát bit cuối rồi dừng hay dừng trước bit cuối (chữ E có length 1 vẫn phải phát 1 xung). Chốt trước khi code.
7. **Exp4:** dot → LEDR0, dash → LEDR1 theo Lab (Pre-Lab cũ ghi LEDR/LEDG). Mỗi xung ON 0,5 s, `data`/`size` cập nhật sau chu kỳ 1 s; mọi mốc thời gian là tham số, sim dùng giá trị nhỏ.
8. Đề ghi "VHDL" ở vài chỗ trong khi code là SystemVerilog; dùng SystemVerilog.

## Giới hạn

- Chỉ mô phỏng chức năng RTL (Verilator); không có timing, không có kết quả trên phần cứng.
- Model tham chiếu trong testbench do cùng người viết khung soạn; ca tính tay (T01–T08) là bằng chứng độc lập với model.
