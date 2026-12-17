# Bảng micro-operation CPU V2

Bộ nhớ có ngõ vào registered: `proc` đặt `ADDR` ở cuối chu kỳ `k`, RAM chốt địa chỉ ở cuối chu kỳ `k+1`, `DIN` hợp lệ trong chu kỳ `k+2`.

Timeline fetch 3 chu kỳ (`T0 → T1 → T2`):
- `T0` (khi `Run = 1`): đưa `R7` (`PC`) lên bus, bật `ADDRin` và `incr_PC`. Cuối `T0`: `ADDR <= PC`, `R7 <= PC + 1`.
- `T1`: chờ RAM chốt `addr_q <= ADDR` ở cuối `T1`.
- `T2`: `DIN = mem[PC]` đã hợp lệ; bật `IRin` để chốt lệnh vào `IR` ở cuối `T2`.

## Fetch (chung cho mọi lệnh)

| Step | Tín hiệu | Ý nghĩa |
|---|---|---|
| T0 | `if (Run)`: `Rout = R7`, `ADDRin = 1`, `incr_PC = 1` | Nạp `ADDR <= PC`, tăng `PC <= PC + 1` |
| T1 | (chờ) | RAM chốt `ADDR` ở cạnh lên cuối `T1` |
| T2 | `IRin = 1` | Chốt `IR <= DIN` ở cạnh lên cuối `T2` |

## Execute (`T3`, `T4`, `T5`)

| Lệnh | T3 | T4 | T5 |
|---|---|---|---|
| `mv Rx,Ry` | `Rout = Yreg`, `Rin = Xreg` | — | — |
| `mvi Rx,#D` | `Rout = R7`, `ADDRin = 1`, `incr_PC = 1` | (chờ RAM chốt `ADDR`) | `DINout = 1`, `Rin = Xreg` |
| `add Rx,Ry` | `Rout = Xreg`, `Ain = 1` | `Rout = Yreg`, `Gin = 1` (`AddSub = 0`) | `Gout = 1`, `Rin = Xreg` |
| `sub Rx,Ry` | `Rout = Xreg`, `Ain = 1` | `Rout = Yreg`, `AddSub = 1`, `Gin = 1` | `Gout = 1`, `Rin = Xreg` |
| `ld Rx,[Ry]` | `Rout = Yreg`, `ADDRin = 1` | (chờ RAM chốt `ADDR`) | `DINout = 1`, `Rin = Xreg` |
| `st Rx,[Ry]` | `Rout = Yreg`, `ADDRin = 1` | `Rout = Xreg`, `DOUTin = 1`, `W_D = 1` | (RAM ghi `mem[ADDR] <= DOUT` ở cuối `T5`; `W_D = 0`) |
| `mvnz Rx,Ry` | `if (G != 0)`: `Rout = Yreg`, `Rin = Xreg` | — | — |

Ghi chú tự kiểm:

1. `PC` (`R7`) được tăng ngay ở `T0`, nên tới `T3` khi thực thi `mv R5,R7`, giá trị `R7` đã trỏ sang địa chỉ lệnh kế tiếp.
2. `mvi` tăng `PC` 2 lần (`T0` cho mã lệnh và `T3` cho immediate); giá trị `#D` hợp lệ trên `DIN` ở `T5`.
3. `W` là FF nên bật `W_D = 1` ở `T4` làm `W = 1` trong suốt `T5`; RAM chốt ghi tại cạnh lên cuối `T5`, khi `ADDR` (`Ry`) và `DOUT` (`Rx`) vẫn giữ nguyên chưa bị lệnh kế tiếp ghi đè.
4. `R7in` và `incr_PC` không bao giờ bật cùng một chu kỳ trong bảng trên; trong `pc_count`, vẫn đặt ưu tiên `R7in` trước `incr_PC`.
5. `mvnz` kiểm tra `G != 0`; `G` chỉ thay đổi bởi `add` và `sub` (nên các lệnh `mv`, `mvi`, `ld`, `st` xen giữa không làm mất cờ `G`).
6. Khi `Run = 0` ở `T0`, FSM giữ nguyên `T0` với mọi tín hiệu điều khiển bằng 0 nên `ADDR` đứng yên và CPU không fetch tiếp.
