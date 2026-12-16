# Spec FPU 8-bit (Lab 3)

## Định dạng

| Bit | 7 | 6..4 | 3..0 |
|---|---|---|---|
| Trường | S (dấu) | E (mũ, bias 3) | F (phần lẻ) |

Giá trị = (−1)^S × 1.F × 2^(E−3). Định trị có bit ẩn: M = {1, F} (5 bit, 16..31 khi nhân 16).
E trong [0..6] ⇒ |giá trị| trong [0.125, 15.5]. Bước nhỏ nhất (ở E = 0) là 1/128.

## Bảng đổi số (tối thiểu 10 số + ca biên)

Tự kiểm lại từng dòng bằng tay trước khi dùng làm bằng chứng.

| Giá trị | S | E | F | Mã hex | Ghi chú |
|---|---|---|---|---|---|
| 1.0 | 0 | 011 | 0000 | `30` | |
| 2.0 | 0 | 100 | 0000 | `40` | |
| 1.5 | 0 | 011 | 1000 | `38` | |
| 0.75 | 0 | 010 | 1000 | `28` | |
| −0.75 | 1 | 010 | 1000 | `A8` | ví dụ trong đề |
| −3.375 | 1 | 100 | 1011 | `CB` | ví dụ trong đề (`11001011`) |
| −2.625 | 1 | 100 | 0101 | `C5` | |
| 8.0 | 0 | 110 | 0000 | `60` | |
| 1.0625 | 0 | 011 | 0001 | `31` | |
| 9.0 | 0 | 110 | 0010 | `62` | |
| 15.5 | 0 | 110 | 1111 | `6F` | lớn nhất (E ≤ 6) |
| 0.125 | 0 | 000 | 0000 | `00` | nhỏ nhất; trùng mã dùng cho "0" khi `z = 1` |

## Chính sách bit-level (khóa ở README, mục ASSUMPTION)

| Hạng mục | Chọn | Ảnh hưởng tới TB |
|---|---|---|
| Bit rơi ra khi dịch căn chỉnh | `GUARD = 0` (cắt bỏ bit dịch ra) | tham số `GUARD` |
| Làm tròn | truncate | cố định trong model |
| Kết quả = 0 | `z = 1`, `result = ZERO_CODE` (`8'h00`) | tham số `ZERO_CODE` |
| Tràn trên (E > 6) | `ov = 1`, result không kiểm | cố định |
| Tràn dưới (E < 0) | `UF_FLUSH = 1` (flush về 0: `z = 1`, `result = 8'h00`, `ov = 0`) | tham số `UF_FLUSH` |

## Vector tính tay (T01–T08 trong TB)

| Test | a | b | s | Phép | Kết quả đúng | Mã kỳ vọng | z | ov |
|---|---|---|---|---|---|---|---|---|
| T01 | `30` | `30` | 0 | 1 + 1 | 2.0 | `40` | 0 | 0 |
| T02 | `30` | `30` | 1 | 1 − 1 | 0 | `ZERO_CODE` | 1 | 0 |
| T03 | `28` | `A8` | 0 | 0.75 + (−0.75) | 0 | `ZERO_CODE` | 1 | 0 |
| T04 | `CB` | `28` | 0 | −3.375 + 0.75 | −2.625 | `C5` | 0 | 0 |
| T05 | `28` | `A8` | 1 | 0.75 − (−0.75) | 1.5 | `38` | 0 | 0 |
| T06 | `6F` | `6F` | 0 | 15.5 + 15.5 | 31 (tràn) | — | 0 | 1 |
| T07 | `60` | `31` | 0 | 8 + 1.0625 | 9.0625 → cắt còn 9.0 | `62` | 0 | 0 |
| T08 | `60` | `31` | 1 | 8 − 1.0625 | 6.9375 | GUARD = 0: `5C` (7.0); giữ đủ: `5B` (6.75) | 0 | 0 |

T08 tính tay với GUARD = 0: 1.0625 = 1.0001₂ × 2⁰, căn về mũ 2³ thì dịch phải 3: `10001 >> 3 = 00010` (mất `001`). `10000 − 00010 = 01110` ⇒ chuẩn hóa dịch trái 1: 1.1100₂ × 2² = 7.0 ⇒ `0_101_1100` = `5C`.
Tự hỏi: vì sao kết quả 7.0 lại lớn hơn đáp số đúng 6.9375, trong khi "cắt" thường làm nhỏ đi?
