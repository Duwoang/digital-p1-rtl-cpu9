# Lab 3: Ghi chú Waveform & ASSUMPTION (FPU 8-bit)

## Waveform (`docs/wave_fpu8.png`)

Tạo lại bằng `bash scripts/make_waves.sh`. Mỗi vector `T01..T08` giữ `1 ns`, khớp bảng vector trong [docs/spec_fpu8.md](spec_fpu8.md):

| Thời điểm | Test | `result` | Cờ |
|---|---|---|---|
| 0–1 ns | T01: `1 + 1` | `01000000` (`2.0`) | |
| 1–2 ns | T02: `1 − 1` | `00000000` | `z = 1` |
| 2–3 ns | T03: `0.75 + (−0.75)` | `00000000` | `z = 1` |
| 3–4 ns | T04: `−3.375 + 0.75` | `11000101` (`−2.625`) | |
| 4–5 ns | T05: `0.75 − (−0.75)` | `00111000` (`1.5`) | |
| 5–6 ns | T06: `15.5 + 15.5` | `00000000` (tràn) | `ov = 1` |
| 6–7 ns | T07: `8 + 1.0625` | `01100010` (`9.0`, truncate) | |
| 7–8 ns | T08: `8 − 1.0625` | `01011100` (`7.0`, `GUARD = 0`) | |

## ASSUMPTION / OPEN QUESTION

1. **`GUARD = 0`:** bit rơi ra khi dịch phải căn chỉnh bị cắt bỏ (`8 − 1.0625` → `0x5C` = `7.0`).
2. **Làm tròn:** cắt (truncate) về phía 0 trên độ lớn.
3. **Mã số 0:** `z = 1`, `result = 8'h00` (`0x00` trùng với `+0.125` nên phải kiểm tra `z` trước).
4. **Tràn trên (`E > 6`):** giữ cờ `ov = 1` (theo Pre-Lab 3), `result` không đảm bảo (`8'h00`).
5. **Tràn dưới (`E < 0`):** `UF_FLUSH = 1`, đẩy về `0` (`z = 1`, `result = 8'h00`, `ov = 0`).
6. **Input `E = 7`:** vẫn xử lý đồng nhất như số chuẩn hóa trong cả RTL và quét vét cạn.
7. **Tổ hợp thuần:** không thêm controller/`Done`; đây là tiền đề mở rộng thành `fpu9_addsub` trong Lab 6 (mũ 4 bit bias 7, `E_MAX = 14`).
