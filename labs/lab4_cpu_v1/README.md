# Lab 4: CPU V1 (`mv`, `mvi`, `add`, `sub`) + ROM

Khởi đầu CPU 9 bit với bus chung, thanh ghi `R0–R7` và FSM `T0–T3` biến mỗi lệnh thành chuỗi micro-op theo chu kỳ.

## Thiết kế

- **Exp1 (`rtl/proc.sv`, `rtl/addsub9.sv`, `rtl/regn.sv`, `rtl/dec3to8.sv`):** bus mux chọn `DIN` / `G` / `R0–R7`; **Exp2 (`rtl/top_e2.sv`, `rtl/counter5.sv`, `rtl/rom32x9.sv`):** hai clock `MClock` (ROM) và `PClock` (CPU).
- Sơ đồ & micro-op: [diagram_v1_datapath.png](docs/diagram_v1_datapath.png), [diagram_v1_fsm.png](docs/diagram_v1_fsm.png), [diagram_v1_system.png](docs/diagram_v1_system.png), [microops_v1.md](docs/microops_v1.md).
- **Điều rút ra:** gán giá trị mặc định đầu `always_comb` cho toàn bộ tín hiệu điều khiển (`Rin`, `Rout`, `Gin`, `Done`) để tránh latch; chuẩn hóa vector `[7:0]` và `for` khởi tạo tương thích cả Verilator lẫn Quartus 18.1.

## Kiểm chứng

| TB | Kiểm gì | Log |
|---|---|---|
| `tb_e1_proc` | V1-T01..T08, Figure 2, đếm chu kỳ `Done`, đọc lại `R0–R7` bằng `mv Rk,Rk`, opcode `100` (NOP) | `results/labs_lab4_cpu_v1__tb_e1_proc.log` |
| `tb_e2_system` | `counter5` + `rom32x9` chạy `mem/prog_e2.hex` (18 lệnh), so với mô phỏng đọc cùng `.hex` | `results/labs_lab4_cpu_v1__tb_e2_system.log` |

Bổ sung: `XRAND=1` (`+verilator+rand+reset+2`, seed `1..3`) trên `tb_e1_proc` & `tb_e2_system` (`6/6` PASS, [xrand log](../../results/labs_cpu__xrand_check.log)); phá thử `3/3` lỗi (`sub AddSub=0`, tắt `DINout`, `Done` ở `T2`) đều bị bắt ([mutation log](../../results/labs_cpu__mutation_check.log)).

## Kết quả

- **Sim & Lint:** `tb_e1_proc` & `tb_e2_system` PASS; `make lint D=labs/lab4_cpu_v1` `0` cảnh báo; waveform [wave_v1_proc.png](docs/wave_v1_proc.png), [wave_v1_system.png](docs/wave_v1_system.png).
- **Quartus (`5CSXFC6D6F31C6`):** `proc` `103` reg / `22` pins (`Tstep_Q` one-hot `4` FF); `top_e2` `113` reg / `14` pins ([results/quartus/README.md](../../results/quartus/README.md)).

## Giả định & Giới hạn

- Chi tiết A1–A7 (opcode `100..111` là NOP + `Done`, async `Resetn` ngoại lệ, waveform & công thức reg) tại [docs/notes_and_assumptions.md](docs/notes_and_assumptions.md).
- Chỉ mô phỏng Verilator và Quartus A&S (chưa STA do dùng 2 clock nút nhấn `MClock`/`PClock`; thanh ghi dữ liệu không reset; chưa chụp RTL Viewer / chạy board).

Hỗ trợ AI: khung RTL ban đầu, testbench và hạ tầng kiểm thử (bản đầu), `mem/prog_e2.asm`, script tự động, sơ đồ. Phần hoàn thiện RTL, bảng micro-op, các quyết định thiết kế và việc đọc kết quả do tôi thực hiện; mọi kết quả được tôi chạy lại.
