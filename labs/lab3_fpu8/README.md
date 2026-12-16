# Lab 3: Bộ cộng/trừ số thực dấu phẩy động 8-bit (`fpu8_addsub`)

Thiết kế khối FPU 8-bit thuần tổ hợp làm tiền đề trực tiếp cho `fpu9_addsub` tích hợp vào CPU V3 ở Lab 6.

## Thiết kế

- Cấu trúc 4 module ([diagram_fpu8.png](docs/diagram_fpu8.png), spec chi tiết tại [docs/spec_fpu8.md](docs/spec_fpu8.md)): `rtl/fpu8_compare.sv` (hoán đổi độ lớn) → `rtl/fpu8_align_addsub.sv` (dịch phải + cộng/trừ định trị) → `rtl/fpu8_normalize.sv` (chuẩn hóa + mũ có dấu 5-bit) → `rtl/fpu8_addsub.sv` (gộp kết quả, cờ `z`, `ov`).
- Định dạng 8 bit: `[7]` S, `[6:4]` E (bias 3), `[3:0]` F (`1.F × 2^(E−3)`).
- **Điều rút ra:** chốt dứt điểm chính sách bit-level (`GUARD=0`, truncate, `UF_FLUSH=1`, `ov` khi `E > 6`) trước khi viết RTL; kiểm tra mạch `always_comb` tổng hợp `0` reg và `0` cảnh báo latch.

## Kiểm chứng

| TB | Kiểm gì | Log |
|---|---|---|
| `tb_fpu8` | `8` vector tính tay (`T01–T08`) + vét cạn `131,072` tổ hợp (`256×256×2`) so với model nguyên | `results/labs_lab3_fpu8__tb_fpu8.log` |

Phá thử (trên bản sao tạm): bỏ chuẩn hóa trái ở `fpu8_normalize.sv` → `22` dòng FAIL; ép `ov = 0` → `22` dòng FAIL.

## Kết quả

- **Sim & Lint:** `tb_fpu8` PASS (`ok=97192 zero=512 ov=30720 uf=2648 mismatch=0`); `make lint D=labs/lab3_fpu8` PASS (`0` cảnh báo).
- **Waveform:** [docs/wave_fpu8.png](docs/wave_fpu8.png) (chi tiết từng vector tại [docs/notes_and_waves.md](docs/notes_and_waves.md)).
- **Quartus (`5CSXFC6D6F31C6`):** `0` thanh ghi, `65` ALUT, `27` chân, `0` lỗi (`results/quartus/lab3_fpu8__fpu8_addsub.map.summary`).

## Giả định & Giới hạn

- Chính sách `GUARD = 0`, `UF_FLUSH = 1`, `ZERO_CODE = 8'h00` ghi chi tiết trong [docs/spec_fpu8.md](docs/spec_fpu8.md) và [docs/notes_and_waves.md](docs/notes_and_waves.md).
- Chỉ mô phỏng chức năng (Verilator) và Quartus A&S; không theo IEEE 754 (không subnormal/NaN/∞), chưa chụp RTL Viewer, chưa chạy board.

Hỗ trợ AI: testbench và hạ tầng kiểm thử (bản đầu), script tự động, sơ đồ. RTL, các quyết định thiết kế và việc đọc kết quả do tôi thực hiện; mọi kết quả được tôi chạy lại.
