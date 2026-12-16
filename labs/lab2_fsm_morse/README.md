# Lab 2: FSM Sequence Detector & Morse Encoder

So sánh thiết kế FSM 9 trạng thái theo ba cách (one-hot Table 1, one-hot sửa đổi Table 2, nhị phân `enum`) và mở rộng thành hệ thống phát mã Morse (`part4`), rèn thói quen viết FSM sạch cho bộ điều khiển CPU.

## Thiết kế

- **Exp1–2:** bộ phát hiện 4 bit `0` hoặc `1` liên tiếp (cho overlap): `rtl/fsm_onehot.sv` + `rtl/dff_r.sv`, `rtl/fsm_onehot0.sv`, `rtl/fsm_binary.sv` ([equations.md](docs/equations.md)).
- **Exp3–4:** bộ phát hiện bằng 2 thanh ghi dịch (`rtl/seq_detect_sr.sv`, `rtl/shift_reg4.sv`) và bộ phát Morse A–H (`rtl/part4.sv`, `rtl/modulo_counter.sv`).
- Sơ đồ: [diagram_e1_table1.png](docs/diagram_e1_table1.png), [diagram_e1_table2.png](docs/diagram_e1_table2.png), [diagram_e2_fsm.png](docs/diagram_e2_fsm.png), [diagram_e3.png](docs/diagram_e3.png), [diagram_e4_fsm.png](docs/diagram_e4_fsm.png), [diagram_e4_datapath.png](docs/diagram_e4_datapath.png).
- **Điều rút ra:** dùng `enum` + gán mặc định đầu `always_comb` để tránh latch và giúp Quartus trích bảng State Machines; đổi tên `dff` → `dff_r` để tránh trùng primitive `DFF` (Warning 12018); bọc `generate ... endgenerate` cho Quartus 18.1.

## Kiểm chứng

| TB | Kiểm gì | Log |
|---|---|---|
| `tb_e1_fsm`, `tb_e1_fsm0`, `tb_e2_fsm_bin` | `y` và `z` qua `T01–T08` + `20,000` chu kỳ ngẫu nhiên (`common/fsm9_tb_body.svh`) | `results/labs_lab2_fsm_morse__tb_e1_fsm.log`, `...__tb_e1_fsm0.log`, `...__tb_e2_fsm_bin.log` |
| `tb_e3_sr` | `z` khớp Exp1 ngay sau reset, `q1`/`q0` = 4 bit `w` gần nhất (`20,000` chu kỳ) | `results/labs_lab2_fsm_morse__tb_e3_sr.log` |
| `tb_e4_morse` | Đủ 8 chữ A–H (dot/dash, LSB trước, `HALF_SEC=4`), async reset `KEY0` | `results/labs_lab2_fsm_morse__tb_e4_morse.log` |

Phá thử: `bash scripts/mutation_check_lab2.sh` bắt `4/4` đột biến Exp1 ([mutation_check.log](../../results/labs_lab2_fsm_morse__mutation_check.log)); 3 lỗi cố ý trên Exp2–4 (bỏ `I`, reset sai `u_sr0`, sai `size <= 1`) cũng FAIL ngay lập tức.

## Kết quả

- **Sim & Lint:** `5/5` TB PASS (`7950/20000` chu kỳ `z=1` nhất quán ở Exp1–3); `make lint` `0` cảnh báo; đủ 6 ảnh waveform `docs/wave_e*.png`.
- **Quartus (`5CSXFC6D6F31C6`):** `fsm_onehot`/`0` `9` reg; `fsm_binary` `4` reg / `5` ALUT (`User-Encoded`) vs `8` reg / `12` ALUT (`One-Hot`); `seq_detect_sr` `8` reg; `part4` `35` reg ([notes_and_waves.md](docs/notes_and_waves.md)).

## Giả định & Giới hạn

- Chi tiết ASSUMPTION (reset Exp3, `KEY1`, kết thúc Morse), bảng waveform và giải đáp câu hỏi đề nằm tại [docs/notes_and_waves.md](docs/notes_and_waves.md).
- Chỉ mô phỏng chức năng (Exp4 dùng `HALF_SEC = 4`, không debounce) và Quartus A&S; chưa chụp RTL Viewer, chưa chạy board.

Hỗ trợ AI: testbench và hạ tầng kiểm thử (bản đầu), script tự động, sơ đồ. RTL, các quyết định thiết kế và việc đọc kết quả do tôi thực hiện; mọi kết quả được tôi chạy lại.
