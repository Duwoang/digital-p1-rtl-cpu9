# Bảng micro-operation CPU V1

Nguồn: Pre-Lab 4 Table 1 (lệnh), Table 2 (tín hiệu theo time step). T0 của mọi lệnh: `IRin` (khi `Run = 1` ở T0 thì sang T1 ở cạnh lên tiếp theo).

| Lệnh | T1 | T2 | T3 |
|---|---|---|---|
| `mv Rx,Ry` | `Rout = Yreg`, `Rin = Xreg`, `Done = 1` | — | — |
| `mvi Rx,#D` | `DINout = 1`, `Rin = Xreg`, `Done = 1` | — | — |
| `add Rx,Ry` | `Rout = Xreg`, `Ain = 1` | `Rout = Yreg`, `Gin = 1` (`AddSub = 0`) | `Gout = 1`, `Rin = Xreg`, `Done = 1` |
| `sub Rx,Ry` | `Rout = Xreg`, `Ain = 1` | `Rout = Yreg`, `AddSub = 1`, `Gin = 1` | `Gout = 1`, `Rin = Xreg`, `Done = 1` |

Next state:

| Hiện tại | Điều kiện | Kế tiếp |
|---|---|---|
| T0 | `Run = 1` (ngược lại giữ `T0`) | `T1` |
| T1 | `mv` hoặc `mvi` | `T0` |
| T1 | `add` hoặc `sub` | `T2` |
| T2 | (mọi trường hợp của `add`/`sub`) | `T3` |
| T3 | (mọi trường hợp của `add`/`sub`) | `T0` |

Ghi chú tự kiểm:

1. `add` cần 2 toán hạng (Rx và Ry) nên phải tạm giữ Rx vào thanh ghi `A` ở T1 rồi mới đưa Ry lên bus ở T2; `mv` chỉ truyền 1 toán hạng qua bus thẳng vào Rx.
2. Ở T2 của `add`, bus mang giá trị `Ry` (`Rout = Yreg`), bộ cộng thấy `A` đã chốt ở cạnh lên kết thúc T1 (chính là `Rx`).
3. `G` được chốt ở cạnh lên kết thúc T2 (`Gin = 1`). Không ghi thẳng `Sum` vào `Rx` ở T2 vì dữ liệu ghi vào `Rx` phải đi qua `BusWires`, mà ở T2 bus đang bận mang `Ry`.
4. Nếu quên gán mặc định `Rin = '0` đầu `always_comb`, các nhánh không gán `Rin` sẽ giữ giá trị cũ, tạo ra latch ngoài ý muốn.
5. `add R3,R3`: ở T1 `A <= R3`, ở T2 bus mang `R3` nên `Sum = R3 + R3`, chốt vào `G`, và T3 ghi `G` vào `R3` — chạy đúng khi `Rx == Ry`.
