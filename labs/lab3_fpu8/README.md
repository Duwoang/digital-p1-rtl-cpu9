# Lab 3: bộ cộng/trừ số thực dấu phẩy động 8 bit (FPU 8-bit)

Trạng thái: **PASS (sim).** Mọi kết quả PASS đều có log trong `results/`.

- **Spec** (chi tiết và chính sách bit-level: [docs/spec_fpu8.md](docs/spec_fpu8.md))
  - Định dạng 8 bit: `[7]` dấu S, `[6:4]` mũ E (bias 3), `[3:0]` phần lẻ F; giá trị = (−1)^S × 1.F × 2^(E−3). Input là số đã chuẩn hóa.
  - Vào: `a[7:0]`, `b[7:0]`, `s` (0 = cộng, 1 = trừ `a − b`). Ra: `result[7:0]` (đã chuẩn hóa), `z` (kết quả bằng 0), `ov` (tràn trên).
  - Mạch tổ hợp, các khối theo đề: so sánh độ lớn → độ lệch mũ → dịch phải định trị nhỏ → cộng/trừ định trị → chuẩn hóa → dấu → phát hiện 0.
- **Nguồn:** đề Lab 3 và Pre-Lab 3. Tự làm: thiết kế và viết RTL theo các bước datapath của đề, chọn chính sách bit-level (GUARD, tràn dưới, mã số 0), chạy mô phỏng, phá thử.
- **Hỗ trợ AI:** viết testbench `tb/tb_fpu8.sv` và bảng vector trong `docs/spec_fpu8.md`; vẽ sơ đồ (`docs/diagram_fpu8.png`) script vẽ waveform (`scripts/vcd2png.py`) và script chạy Quartus (`scripts/quartus_map_all.ps1`).
- **Chạy** (WSL, từ gốc repo): `make sim D=labs/lab3_fpu8 T=tb_fpu8`; thêm `WAVE=1` để xuất `wave.vcd`. Lint: `make lint D=labs/lab3_fpu8`.

## Cấu trúc file

| Khối | File |
|---|---|
| Top (ghép các khối, xử lý cờ `z`, `ov`) | `rtl/fpu8_addsub.sv` |
| Tách trường và so sánh độ lớn `{E, M}` | `rtl/fpu8_compare.sv` |
| Căn chỉnh định trị nhỏ và cộng/trừ độ lớn | `rtl/fpu8_align_addsub.sv` |
| Chuẩn hóa định trị và cập nhật mũ 5-bit có dấu | `rtl/fpu8_normalize.sv` |
| Testbench | `tb/tb_fpu8.sv` |
| Spec + chính sách bit-level + vector tính tay | `docs/spec_fpu8.md` |
| Sơ đồ datapath (mỗi khối ứng với một module RTL) | `docs/diagram_fpu8.png` (nguồn TikZ ở `docs/diagrams_src/`) |

Cổng của top:

```systemverilog
module fpu8_addsub (
  input  logic [7:0] a, b,
  input  logic       s,        // 0 = a + b, 1 = a - b
  output logic [7:0] result,
  output logic       z,        // 1 khi kết quả bằng 0
  output logic       ov        // 1 khi tràn trên (mũ sau chuẩn hóa > 6)
);
```

## Testbench làm gì

- **T01–T08:** vector tính tay (bảng trong `docs/spec_fpu8.md`), độc lập với model.
- **T09:** vét cạn 256 × 256 × 2 = 131 072 tổ hợp, so với model tham chiếu trong TB. Model tính trên định trị 5 bit bằng số nguyên, không chép cấu trúc RTL.
- Chính sách (GUARD, underflow, mã của số 0) là tham số đầu file TB, phải khớp mục ASSUMPTION bên dưới.

## Kết quả (mô phỏng Verilator 5.020)

| Hạng mục | Testbench | Kết quả | Bằng chứng |
|---|---|---|---|
| Vector tính tay T01–T08 | `tb_fpu8` | PASS (8/8 vector) | `results/labs_lab3_fpu8__tb_fpu8.log` |
| Vét cạn 131 072 tổ hợp | `tb_fpu8` | PASS (`ok=97192 zero=512 ov=30720 uf=2648 mismatch=0`) | như trên |
| Lint | `make lint D=labs/lab3_fpu8` | PASS (`-Wall`, 0 cảnh báo) | `results/labs_lab3_fpu8__lint.log` |
| Kiểm tra testbench bắt được lỗi (cố ý phá RTL) | `tb_fpu8` | DONE (trên bản sao tạm): (1) bỏ dịch trái chuẩn hóa ở `fpu8_normalize.sv` → 22 dòng FAIL (`T08_sub_8_1.0625_guard` ra `5e` thay vì `5c` + 20 ca `T09`); (2) ép `ov = 1'b0` ở `fpu8_addsub.sv` → 22 dòng FAIL (`T06_add_15.5_15.5_ov` `ov=0` thay vì `1` + 20 ca `T09`) | — |
| Waveform | | DONE (`T01..T08` trên `docs/wave_fpu8.png`) | `docs/wave_fpu8.png` |
| Tổng hợp Quartus 18.1 (Analysis & Synthesis, Cyclone V `5CSEMA5F31C6`) | | PASS, 0 lỗi: 0 thanh ghi, 65 ALUT, 27 chân; không có cảnh báo latch, xác nhận mạch thuần tổ hợp | `results/quartus/lab3_fpu8__fpu8_addsub.map.summary` |
| RTL Viewer (Quartus) | | NOT RUN (chưa chụp ảnh netlist) | |
| Nạp FPGA, quan sát LED | | NOT RUN (không có board) | |

## Waveform

`docs/wave_fpu8.png`: vẽ từ VCD (`make sim ... WAVE=1`) bằng `scripts/vcd2png.py`, tạo lại bằng `bash scripts/make_waves.sh`. Mỗi vector T01–T08 giữ 1 ns, đã đối chiếu với bảng vector tính tay trong `docs/spec_fpu8.md`.

| Thời điểm | Test | `result` | Cờ |
|---|---|---|---|
| 0–1 ns | T01: 1 + 1 | `01000000` (2.0) | |
| 1–2 ns | T02: 1 − 1 | `00000000` | `z = 1` |
| 2–3 ns | T03: 0.75 + (−0.75) | `00000000` | `z = 1` |
| 3–4 ns | T04: −3.375 + 0.75 | `11000101` (−2.625) | |
| 4–5 ns | T05: 0.75 − (−0.75) | `00111000` (1.5) | |
| 5–6 ns | T06: 15.5 + 15.5 | `00000000` (không đảm bảo) | `ov = 1` |
| 6–7 ns | T07: 8 + 1.0625 | `01100010` (9.0, đã cắt) | |
| 7–8 ns | T08: 8 − 1.0625 | `01011100` (7.0, GUARD = 0) | |

## ASSUMPTION / OPEN QUESTION

1. **Bit dịch ra khi căn chỉnh (GUARD):** chọn `GUARD = 0` (bit rơi ra khi dịch phải bị mất). Hai cách cho kết quả khác nhau (ví dụ `8 − 1.0625`: mất bit ra `0x5C` = 7.0, giữ đủ ra `0x5B` = 6.75). Đề không quy định.
2. **Làm tròn:** cắt (truncate) về phía 0 trên độ lớn; không làm tròn. Đề không quy định.
3. **Số 0:** định dạng không có mã riêng cho 0 (`0x00` là +0.125). Khi kết quả bằng 0: `z = 1`, `result = 8'h00`; người dùng phải xem `z` trước khi đọc `result`.
4. **Tràn trên:** mũ sau chuẩn hóa > 6 (|kết quả| ≥ 16) thì `ov = 1`, `result` không đảm bảo (`8'h00`). `ov` có trong Pre-Lab 3 nhưng không có trong bảng IO của Lab 3; giữ lại vì cần cho ca biên.
5. **Tràn dưới:** mũ sau chuẩn hóa < 0 (0 < |kết quả| < 0.125, xảy ra khi trừ hai số gần bằng nhau): chọn `UF_FLUSH = 1`, coi như 0 (`z = 1`, `result = 8'h00`, `ov = 0`).
6. **Mũ E = 7:** đề nói E trong `[0..6]`; input có `E = 7` vẫn được xử lý như số thường trong cả RTL và TB vét cạn.
7. **Controller / Done:** đề cho phép thêm controller và tín hiệu Done; bản này là mạch thuần tổ hợp, không có `Done`.
8. **Đổi sang 9 bit (Lab 6):** mũ 4 bit, bias 7. Không tái dùng mù testbench này; tham số hóa lại model khi tới Lab 6.

## Giới hạn

- Chỉ mô phỏng chức năng RTL (Verilator); không có timing, không có kết quả trên phần cứng.
- Đúng "bit-exact" theo chính sách đã chọn ở trên, không phải theo IEEE 754 (không có round-to-nearest-even, subnormal, ±0, ∞, NaN).
