# Lab 0: smoke test `counter4` (G0 — kiểm tra toolchain)

Mục đích: xác nhận Verilator + make (WSL2), `common/check.svh` và `scripts/regress.sh` chạy đúng trước khi vào Lab 1. Không thuộc Lab nào của môn học.

- **Spec**
  - Vào: `clk`, `rst_n` (reset **đồng bộ**, tích cực thấp), `en`. Ra: `q[3:0]`.
  - Tại cạnh lên clk: `rst_n=0` → `q=0` (ưu tiên hơn `en`); `en=1` → `q+1`; `en=0` → giữ.
  - Biên: `F + 1` tràn về `0`, không có cờ carry.
- **Nguồn:** tự đặt spec cho G0, không theo đề môn học. Mã khởi tạo có tham khảo công cụ AI; đã tự đọc, chạy và hiểu.
- **Sơ đồ:** không vẽ (1 thanh ghi 4 bit + bộ cộng 1 + mux reset/enable).
- **Chạy** (WSL, từ gốc repo): `make sim D=labs/lab0_smoke T=tb_counter4`, thêm `WAVE=1` để xuất `wave.vcd`.

## Kết quả (mô phỏng Verilator 5.020)

| Test | Nội dung | Kết quả |
|---|---|---|
| T01 | reset lúc bắt đầu → `q=0` | PASS (yếu, xem Giới hạn) |
| T02 | `en=1`, 3 xung → 3 | PASS |
| T03 | `en=0` → giữ 3 | PASS |
| T04 | 3 + 13 xung → tràn về 0 | PASS |
| T05a/b | đếm đến 5, hạ `rst_n` khi `en=1` → 0 | PASS |
| Lint | `make lint D=labs/lab0_smoke` | PASS (`-Wall`, 0 cảnh báo; `results/labs_lab0_smoke__lint.log`) |

Bằng chứng: `results/labs_lab0_smoke__tb_counter4.log`

## Giới hạn

- Chỉ mô phỏng chức năng; không có timing, không chạy trên board.
- T01 yếu vì Verilator khởi tạo thanh ghi bằng 0: bỏ nhánh reset thì T01 vẫn PASS. Bằng chứng reset thật là T05b.
- `SIM=questa` chưa chạy thử.