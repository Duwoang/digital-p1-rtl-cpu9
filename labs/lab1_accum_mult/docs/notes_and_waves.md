# Lab 1: Ghi chú chi tiết, ASSUMPTION & Waveform

## Waveform

Chụp từ GTKWave (`make sim D=labs/lab1_accum_mult T=<tb> WAVE=1`), đã đối chiếu từng xung với kỳ vọng trong testbench:

| Hình | Nội dung |
|---|---|
| `docs/wave_e1.png` | Exp 1 (0–65 ns): đủ 4 tổ hợp (carry, overflow): `01`, `7F` (overflow), `80` (carry+overflow), `FF`, `01` (carry, không overflow) |
| `docs/wave_e2.png` | Exp 2 (0–80 ns): các ca trừ và overflow khi trừ; xung reset bất đồng bộ ở 40 ns làm `s_q` về `0` ngay, không đợi `clk` |
| `docs/wave_e3.png` | Exp 3 (0–75 ns): nạp `A=0C`, `B=0B`, `p_q=0084` (`132`) sau xung thứ 3; `d=5A` khi `ea=eb=0` không ghi vào thanh ghi |
| `docs/wave_e3_reset.png` | Exp 3 (200–305 ns): `rst_n` hạ ở 260 ns nhưng `p_q` còn `003F` đến xung 265 ns mới về `0` (reset đồng bộ) |
| `docs/wave_e4.png` | Exp 4 (0–220 ns): `add`, `sub` (kể cả kết quả âm `FFFE`, `FF01`), `mul` (`0084`, `FE01`), latency 2 chu kỳ |

## ASSUMPTION / OPEN QUESTION

1. **Figure 1 (`accum8`):** giả định bộ cộng dùng ngõ vào `A` trực tiếp, thanh ghi `a_q` chỉ phục vụ hiển thị.
2. **Độ rộng Exp 1:** đề ghi "4-bit adder" nhưng hình là accumulator 8 bit → thiết kế `adder_n` tham số hóa `N` và đã kiểm vét cạn cả `N=4` lẫn `N=8`.
3. **Carry khi trừ:** dùng `b = ~B`, `cin = 1`, nên `c_q = 1` nghĩa là không mượn.
4. **Tham chiếu tài liệu Exp 3:** đề ghi nhầm "pre lab 3", thực chất bộ nhân nằm ở Pre-Lab 1 Ex.2.
5. **Định dạng ngõ ra `alu8`:** `add` mở rộng `0` lên 16 bit (`9` bit có nghĩa), `sub` = `(a - b) mod 2^16`, `mul` = `16` bit, `sel` khác = `0`; reset chọn đồng bộ.
6. **`hex7seg`:** bảng mã 7 đoạn tích cực thấp chỉ kiểm tính nhất quán trong sim, chưa đối chiếu manual DE10-Standard.
