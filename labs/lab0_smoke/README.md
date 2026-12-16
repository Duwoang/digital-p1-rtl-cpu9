# Lab 0: Smoke test `counter4` (Gate G0)

Kiểm tra nhanh toolchain (Verilator 5.020, `make`, `common/check.svh`, `scripts/regress.sh`) trước khi vào chuỗi datapath/CPU.

## Thiết kế

- `rtl/counter4.sv`: thanh ghi đếm 4 bit (`clk`, `rst_n` đồng bộ tích cực thấp ưu tiên hơn `en`, `en = 1` tăng `q + 1`, tràn `F → 0`).
- **Điều rút ra:** dùng `always_ff` với `<=` cho thanh ghi; Verilator khởi tạo FF bằng `0` nên ca reset `t=0` chỉ có giá trị khi đi kèm ca hạ `rst_n` giữa lúc đang đếm (`T05b`).

## Kiểm chứng & Kết quả

| Hạng mục | Lệnh / Testbench | Kết quả | Bằng chứng |
|---|---|---|---|
| Mô phỏng `tb_counter4` (T01–T05) | `make sim D=labs/lab0_smoke T=tb_counter4` | PASS (`5/5` kiểm) | `results/labs_lab0_smoke__tb_counter4.log` |
| Lint `-Wall` | `make lint D=labs/lab0_smoke` | PASS (`0` cảnh báo) | `results/labs_lab0_smoke__lint.log` |

## Giả định & Giới hạn

- Reset đồng bộ tích cực thấp (`rst_n`); không có cờ carry; chỉ mô phỏng chức năng (chưa chạy board hay `SIM=questa`).

Hỗ trợ AI: testbench và hạ tầng kiểm thử (bản đầu), script tự động. RTL tham khảo bản mẫu, tự đọc hiểu và kiểm chứng; mọi kết quả được tôi chạy lại.
