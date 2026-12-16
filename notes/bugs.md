# Bug log

Mỗi lỗi một dòng. Mục đích: chứng minh đã debug thật và có test chặn lỗi quay lại.

| Ngày | Module | Triệu chứng | Nguyên nhân | Cách sửa | Test chặn tái phát |
|---|---|---|---|---|---|
| 2026-12-16 | Lab 2 `fsm_onehot`, `fsm_onehot0` | Verilator chạy bình thường, nhưng Quartus 18.1 không biên dịch được vòng `for (genvar i = 0; ...)` sinh 9 flip-flop | Vòng lặp sinh phần cứng viết thiếu khối `generate`; Quartus 18.1 không chấp nhận cách viết rút gọn này | Khai báo `genvar i;` riêng, bọc vòng lặp trong `generate ... endgenerate` (commit `dbc11d4`) | Quartus A&S 0 lỗi (`results/quartus/lab2_fsm_onehot*`); `tb_e1_fsm`, `tb_e1_fsm0` |
| 2026-12-16 | Lab 2 `dff` | Quartus Warning 12018: entity `dff` bị bỏ qua | Trùng tên primitive `DFF` của Quartus, nên Quartus dùng primitive thay cho module trong repo | Đổi tên module thành `dff_r` (`labs/lab2_fsm_morse/rtl/dff_r.sv`) | Quartus A&S không còn Warning 12018; `tb_e1_fsm`, `tb_e1_fsm0` |
| 2026-12-16 | `scripts/quartus_map_all.ps1` | Báo cáo Quartus Lab 1–3 ghi `Device = 5CSEMA5F31C6` | Dùng mã chip của DE1-SoC thay vì DE10-Standard | Đổi `DEVICE` sang `5CSXFC6D6F31C6` và chạy lại 10 project Lab 1–3 | Kiểm dòng `; Device ; 5CSXFC6D6F31C6` trong `results/quartus/lab1_*`, `lab2_*`, `lab3_*` `.map.rpt` |
