# Bảng micro-operation CPU V3 (bổ sung cho `addf`)

Giữ nguyên toàn bộ fetch (`T0..T2`) và các lệnh V2 (`mv`, `mvi`, `add`, `sub`, `ld`, `st`, `mvnz`).
Mở rộng `Gout` thành 2 bit (`10` = chọn `G`, `01` = chọn `GF`) và bổ sung thanh ghi `AF`, `GF` cho `fpu9_addsub`:

| Lệnh | T3 | T4 | T5 |
|---|---|---|---|
| `addf Rx,Ry` | `Rout = Xreg`, `AFin = 1` | `Rout = Yreg`, `GFin = 1` (`s = 0`) | `Gout = 2'b01`, `Rin = Xreg` |

Ghi chú: `addf` chỉ cập nhật `GF`, không đụng `G`, nên `mvnz` sau `addf` vẫn xét kết quả `G` của `add`/`sub` trước đó.
