# Lab 6: Ghi chú Vector FPU 9-bit, Đường găng, Waveform & ASSUMPTION

## Vector tính tay `fpu9` (bias 7, `E_MAX = 14`)

| Giá trị | Mã | Giá trị | Mã |
|---|---|---|---|
| `1.0` | `070` | `8.0` | `0A0` |
| `2.0` | `080` | `1.0625` | `071` |
| `1.5` | `078` | `9.0` | `0A2` |
| `0.75` / `−0.75` | `068` / `168` | `7.0` / `6.75` | `09C` / `09B` |
| `−3.375` | `18B` | `248` (`E = 14`, lớn nhất) | `0EF` |
| `−2.625` | `185` | | |

## Waveform, Thanh ghi & Đường găng Quartus (`5CSXFC6D6F31C6`)

| Hình | Nội dung |
|---|---|
| `docs/wave_fpu9.png` | FPU 9-bit `fpu9_addsub` (0–8 ns): 8 vector tính tay `T01..T08` (`080`, `000` với `z=1`, `185`, `078`, `ov=1`, `0A2`, `09C`) |
| `docs/wave_v3_system.png` | V3 `top_sys` chạy `addf_demo`: xung `W` ghi `LEDR` lần lượt `07C → 084 → 08A → 090 → 093 → 096` (`1.75 → 5.5`) |

- **Khớp thanh ghi:** `top_sys` V3 (`153` reg) = V2 (`135` reg) + `AF` (`9`) + `GF` (`9`). `fpu9_addsub` thuần tổ hợp (`0` reg, `30` pins).
- **Đường găng (`results/quartus/lab6_top_sys__critical_path.txt`):** `Fmax` giảm từ `119.69 MHz` (V2) xuống `58.52 MHz` (V3) vì đường găng dài nhất (Slow 1100mV 85C) đi từ `proc:u_proc|regn:u_ir|Q[4]` → giải mã `decY`/`Rout` → `BusWires` → logic tổ hợp `fpu9_addsub` → `proc:u_proc|regn:u_gf|Q[8]` (`Data Delay = 16.823 ns`, `Setup Slack = +2.913 ns`).

## ASSUMPTION / OPEN QUESTION

1. **Chính sách FPU:** giữ như Lab 3 (`GUARD = 0`, truncate, tràn dưới flush về `0`, mã số `0 = 9'h000`, ngưỡng tràn trên `E_MAX = 14`).
2. **`addf` khi tràn trên:** khi `ov = 1`, `fpu9_addsub` xuất `result = 9'h000` và CPU ghi `000` vào `Rx`. Testbench kiểm trực tiếp hành vi này (`OV_CODE = 9'h000`, `CHECK_OV_CPU = 1`).
3. **`mvnz` sau `addf`:** `mvnz` chỉ xét `G` của `add/sub`, không xét `GF` (`MVNZ_G_ONLY = 1`).
4. **Opcode `addf = 111` & tín hiệu `AddSubF`:** `111` là opcode duy nhất còn lại sau `ld/st/mvnz = 100/101/110`. `proc` tạo tín hiệu `AddSubF` từ FSM (mặc định `0`) nối vào `.s(AddSubF)` của `fpu9_addsub` để khớp spec mở rộng.
5. **FPU tổ hợp & bảng latency V3** (khai báo qua `LAT_FETCH = 3`, `LAT_SHORT = 1`, `LAT_LONG = 3` trong `common/cpu9_tb_harness.svh`): `fpu9_addsub` tính xong trong 1 chu kỳ (`T4`) và chốt vào `GF`, nên `addf` mất **6 chu kỳ** (`T0..T5`); `mv`/`mvnz` = **4 chu kỳ**; `mvi`/`add`/`sub`/`ld`/`st` = **6 chu kỳ**.
6. **Reset & tên `Resetn`:** giống V2 (`Tstep_Q = T0`, `R7/PC = 0`, `W = 0` khi `Resetn = 0` bất đồng bộ; `R0–R6`, `A`, `G`, `AF`, `GF`, `IR`, `ADDR`, `DOUT` không reset). Tên `Resetn` giữ theo đề.
