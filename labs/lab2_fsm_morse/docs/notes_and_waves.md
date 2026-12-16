# Lab 2: Câu hỏi của đề, Waveform & ASSUMPTION

## Câu hỏi của đề

- **Exp2, so sánh mã hóa:** One-hot (Exp1) dùng **9 flip-flop** (mỗi trạng thái 1 bit, giải mã trạng thái chỉ đọc 1 bit); mã nhị phân 4 bit (Exp2) dùng **4 flip-flop** (nhưng giải mã trạng thái phải so cả 4 bit và có 7 mã thừa `1001..1111` cần nhánh `default: next = A`). Báo cáo State Machines (Quartus 18.1, `5CSXFC6D6F31C6`): `User-Encoded` giữ mã Table 3 (**4 thanh ghi, 5 ALUT**); `One-Hot` tự mã hóa lại theo one-hot sửa đổi (A = toàn 0, bit `state.A` đảo), còn **8 thanh ghi, 12 ALUT**. Ở FSM nhỏ này, binary tiết kiệm cả FF lẫn ALUT; lợi thế it logic/tốc độ của one-hot rõ hơn ở FSM lớn.
- **Exp3, một thanh ghi dịch có đủ không?** **Có.** Dùng **1 thanh ghi dịch 4 bit** lưu 4 bit `w` gần nhất (`q[3:0]`), kèm bộ đếm/cờ `valid` đếm đủ 4 chu kỳ sau reset để chặn `z = 1` sớm; sau đó `z = (&q) | (~|q)`. Dùng 2 thanh ghi reset ngược pha (`0000` và `1111`) như Figure 4 giúp bỏ được bộ đếm `valid`.

## Waveform

Exp1: chụp GTKWave. Exp2–4: tạo lại bằng `bash scripts/make_waves.sh`.

| Hình | Nội dung |
|---|---|
| `docs/wave_e1_table1.png` | Exp1 Table 1 (0–210 ns): reset sync về `001` (A); 5 bit `0` qua B→C→D→E (`z=1` trong 2 chu kỳ, overlap); 5 bit `1` qua F→G→H→I (`z=1`); ngắt chuỗi I→B→F→G→B, D→F |
| `docs/wave_e1_table2.png` | Exp1 Table 2 (0–130 ns): chuỗi `0`/`1` liên tiếp cho `z=1` tương tự Table 1 với mã A = `000000000` |
| `docs/wave_e1_table2_reset.png` | Exp1 Table 2 (190–310 ns): `resetn` xuống ở 280 ns nhưng `y` chỉ về A ở xung kế 285 ns (reset đồng bộ) |
| `docs/wave_e2.png` | Exp2 (`fsm_binary`, 0–180 ns): `0000` → `0001..0100` (`z=1`) → `0101..1000` (`z=1`) |
| `docs/wave_e3.png` | Exp3 (`seq_detect_sr`, 0–180 ns): sau reset `q1=0000`, `q0=1111` nên `z=0`; nhận đủ 4 bit `0` hoặc 4 bit `1` kéo `z=1` |
| `docs/wave_e4.png` | Exp4 (`part4`, 250–500 ns, `SW=000` chữ A): nhấn `KEY[1]=0` nạp `data=0010`, `size=2` → phát dot (`LEDR=01`) 4 chu kỳ, `OFF`, phát dash (`LEDR=10`) 4 chu kỳ → `IDLE` |

## ASSUMPTION / OPEN QUESTION

1. **Reset:** Exp1–3 dùng `SW0` reset đồng bộ tích cực thấp; Exp4 dùng `KEY0` reset bất đồng bộ (không theo skeleton `posedge rst` cũ của Pre-Lab).
2. **Đánh số bảng:** bảng nhị phân là Table 2 trong Pre-Lab nhưng là Table 3 trong Lab.
3. **Tên bit Exp1:** `y0 = A, ..., y8 = I`; `LEDR8..0 = y8..y0`, `LEDR9 = z`.
4. **Exp3 thanh ghi dịch:** dùng chung công tắc reset đồng bộ với Exp1; `u_sr1` reset về `4'b0000`, `u_sr0` reset về `4'b1111`, `z = (&q1) | (~|q0)`.
5. **Exp4 điểm dừng Morse:** "size bằng 1" là ký hiệu cuối (`size <= 3'd1` khi xong pha `ON` thì về `IDLE`).
6. **Exp4 xung nhịp & LED:** dot → `LEDR0`, dash → `LEDR1`; `HALF_SEC = 4` khi sim (`25,000,000` cho 0,5 s @ 50 MHz). `data`/`size` cập nhật cuối pha `ON`.
7. **Exp4 nút `KEY1`:** bắt mức tích cực thấp (`~KEY[1]`) ở `IDLE`, chốt `SW` vào `data`/`size` nên đổi `SW` giữa chừng không ảnh hưởng; giữ nút quá lâu sẽ phát lại.
8. **Ngôn ngữ mô tả phần cứng:** dùng SystemVerilog cho đồng bộ dù vài chỗ trong đề ghi "VHDL".
