# Lab 1: accumulator + multiplier + ALU

- **Spec**
  - `accum8` (Exp 1–2): `S <= S ± A` mỗi cạnh lên clk; `add_sub=1` là trừ; `c_q`, `v_q` đăng ký; reset **bất đồng bộ**, tích cực thấp.
  - `reg_mult8` (Exp 3): thanh ghi A, B có enable `ea`/`eb`, `p_q = A*B` đăng ký; reset **đồng bộ**, tích cực thấp; `p_q` hợp lệ sau xung thứ 3 kể từ lúc nạp A.
  - `alu8` (Exp 4): `sel` 000 add / 001 sub / 010 mul, thanh ghi vào và ra, latency 2 chu kỳ; reset đồng bộ.
  - Khối nền: `fa` → `adder_n` (ripple-carry, overflow = `c[N] ^ c[N-1]`) → `mult8` (array multiplier). Phép trừ dùng `b=~B, cin=1`.
  - `hex7seg`: giải mã 7 đoạn tích cực thấp (chỉ kiểm bảng mã trong sim).
- **Nguồn:** đề Lab 1 và Pre-Lab 1 (Exp 1–4). Tự làm: đọc hiểu và kiểm tra từng module, chạy mô phỏng, phá thử, chụp waveform, các lựa chọn ASSUMPTION.
- **Hỗ trợ AI:** mã khởi tạo RTL và testbench; vẽ sơ đồ (`docs/diagram_*.png`) và script chạy Quartus (`scripts/quartus_map_all.ps1`).
- **Chạy** (WSL, từ gốc repo):
  - `make sim D=labs/lab1_accum_mult T=<tb>` với `<tb>` ∈ `tb_adder_n`, `tb_mult8`, `tb_e1_accum`, `tb_e2_addsub`, `tb_e3_regmult`, `tb_e4_alu`, `tb_hex7seg`
  - thêm `WAVE=1` để xuất `wave.vcd` (đã gitignore), mở bằng `gtkwave wave.vcd`
  - `bash scripts/regress.sh` chạy mọi testbench rồi lint mọi lab, log ở `results/`

## Cấu trúc file

| Phần | RTL | Testbench | Sơ đồ |
|---|---|---|---|
| Khối nền | `rtl/fa.sv`, `rtl/adder_n.sv`, `rtl/mult8.sv` | `tb/tb_adder_n.sv`, `tb/tb_mult8.sv` | — |
| Exp 1–2 | `rtl/accum8.sv` | `tb/tb_e1_accum.sv`, `tb/tb_e2_addsub.sv` | `docs/diagram_e1_e2.png` |
| Exp 3 | `rtl/reg_mult8.sv` | `tb/tb_e3_regmult.sv` | `docs/diagram_e3.png` |
| Exp 4 | `rtl/alu8.sv` | `tb/tb_e4_alu.sv` | `docs/diagram_e4.png` |
| 7 đoạn | `rtl/hex7seg.sv` | `tb/tb_hex7seg.sv` | — |

Sơ đồ vẽ bằng TikZ/CircuiTikZ, nguồn ở `docs/diagrams_src/` (cách build: xem README trong đó).

## Kết quả (mô phỏng Verilator 5.020)

| Hạng mục | Testbench | Kết quả | Bằng chứng |
|---|---|---|---|
| adder 4/8 bit vét cạn + ca overflow mẫu | `tb_adder_n` | PASS | `results/labs_lab1_accum_mult__tb_adder_n.log` |
| mult8 vét cạn 65536 cặp | `tb_mult8` | PASS | `results/labs_lab1_accum_mult__tb_mult8.log` |
| Exp 1: accumulator (4 tổ hợp carry/overflow, reset async, random) | `tb_e1_accum` | PASS | `results/labs_lab1_accum_mult__tb_e1_accum.log`, `docs/wave_e1.png` |
| Exp 2: add_sub | `tb_e2_addsub` | PASS | `results/labs_lab1_accum_mult__tb_e2_addsub.log`, `docs/wave_e2.png` |
| Exp 3: multiplier có thanh ghi (enable, reset đồng bộ, random) | `tb_e3_regmult` | PASS | `results/labs_lab1_accum_mult__tb_e3_regmult.log`, `docs/wave_e3.png`, `docs/wave_e3_reset.png` |
| Exp 4: ALU | `tb_e4_alu` | PASS | `results/labs_lab1_accum_mult__tb_e4_alu.log`, `docs/wave_e4.png` |
| bảng mã 7 đoạn | `tb_hex7seg` | PASS (chỉ kiểm nhất quán, chưa đối chiếu manual DE10) | `results/labs_lab1_accum_mult__tb_hex7seg.log` |
| Lint (`make lint D=labs/lab1_accum_mult`) | — | PASS (`verilator --lint-only -Wall`, 0 cảnh báo) | `results/labs_lab1_accum_mult__lint.log` |
| Kiểm tra testbench bắt được lỗi (cố ý phá RTL) | — | DONE: bỏ `^ c[N-1]` ở `ovf` của `adder_n` → `tb_adder_n` FAIL; bỏ `or negedge rst_n` ở `accum8` → `tb_e1_accum` T12 FAIL. Đã trả code về nguyên bản, `regress.sh` toàn PASS | — |
| Tổng hợp Quartus 18.1 (Analysis & Synthesis, Cyclone V `5CSEMA5F31C6`) | — | PASS, 0 lỗi: `accum8` 18 thanh ghi, 19 ALUT; `reg_mult8` 32 thanh ghi, 141 ALUT; `alu8` 35 thanh ghi, 180 ALUT. Số thanh ghi khớp RTL | `results/quartus/lab1_*.map.summary`, `results/quartus/README.md` |
| RTL Viewer (Quartus) | — | NOT RUN (chưa chụp ảnh netlist) | — |
| Ghép chân SW/KEY/LEDR/HEX trên DE10 | — | NOT RUN (không có board) | — |

## Waveform

Chụp từ GTKWave (`WAVE=1`), đã đối chiếu từng xung với kỳ vọng trong testbench.

| Hình | Nội dung |
|---|---|
| `docs/wave_e1.png` | Exp 1 (0–65 ns): đủ 4 tổ hợp (carry, overflow): `01`, `7F` (overflow), `80` (carry+overflow), `FF`, `01` (carry, không overflow) |
| `docs/wave_e2.png` | Exp 2 (0–80 ns): các ca trừ và overflow khi trừ; xung reset bất đồng bộ ở 40 ns làm `s_q` về 0 ngay, không đợi clk |
| `docs/wave_e3.png` | Exp 3 (0–75 ns): nạp A=`0C`, B=`0B`, `p_q = 0084` (132) sau xung thứ 3; `d=5A` khi `ea=eb=0` không ghi vào thanh ghi |
| `docs/wave_e3_reset.png` | Exp 3 (200–305 ns): `rst_n` hạ ở 260 ns nhưng `p_q` còn `003F` đến xung 265 ns mới về 0 (reset đồng bộ) |
| `docs/wave_e4.png` | Exp 4 (0–220 ns): add, sub (kể cả kết quả âm `FFFE`, `FF01`), mul (`0084`, `FE01`), latency 2 chu kỳ |

## ASSUMPTION / OPEN QUESTION

1. Figure 1 (accumulator) là hình, chưa đối chiếu: đang giả định adder dùng `A` trực tiếp, `a_q` chỉ để hiển thị.
2. Đề Exp 1 ghi "4-bit adder" nhưng hình là accumulator 8 bit: làm 8 bit, `adder_n` có tham số `N` và đã kiểm cả N=4.
3. Carry khi trừ: `c_q=1` nghĩa là không mượn.
4. Đề Exp 3 tham chiếu "pre lab 3": nhiều khả năng đề gõ nhầm, multiplier nằm ở Pre-Lab 1 Ex.2.
5. Định dạng kết quả ALU không được đề nêu: add = 9 bit zero-extend, sub = `(a-b) mod 2^16`, mul = 16 bit, `sel` khác = 0. Reset ALU chọn đồng bộ.
6. `hex7seg`: bảng mã chưa đối chiếu với manual DE10-Standard.

## Giới hạn

- Chỉ mô phỏng chức năng RTL (Verilator); không có timing, không có kết quả trên phần cứng.
- `tb_e1_accum` T01 (reset async lúc t=0) yếu vì Verilator khởi tạo bằng 0; bằng chứng reset async thật là T12 (hạ reset giữa chừng, xa cạnh clk).
- Model kiểm trong testbench do cùng người viết RTL soạn; các ca directed đã được cross-check bằng tính tay.
