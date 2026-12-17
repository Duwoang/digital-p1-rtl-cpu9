# Lab 5: CPU V2 (`PC`, `ld`, `st`, `mvnz`) + RAM + LED

Nâng cấp V1 thành CPU dùng bộ nhớ hợp nhất: `R7` làm `PC`, đọc/ghi RAM đồng bộ `128×9`, đồng bộ `Run` qua `sync2` và xuất `LEDR`.

## Thiết kế

- **CPU V2 (`rtl/proc.sv`, `rtl/pc_count.sv`, `rtl/addsub9.sv`):** thêm `ADDR`, `DOUT`, FF `W` và bước `T1` chờ RAM registered chốt địa chỉ fetch; **Hệ thống (`rtl/top_sys.sv`, `rtl/ram128x9.sv`, `rtl/sync2.sv`):** giải mã `A8A7 = 00` (RAM) / `01` (`LEDR`).
- Sơ đồ & micro-op: [diagram_v2_datapath.png](docs/diagram_v2_datapath.png), [diagram_v2_fsm.png](docs/diagram_v2_fsm.png), [diagram_v2_system.png](docs/diagram_v2_system.png), [microops_v2.md](docs/microops_v2.md).
- **Điều rút ra:** độ trễ 1 chu kỳ của RAM registered bắt buộc fetch phải qua 3 nhịp (`T0..T2`); nhớ đặt `W` bằng FF để glitch không ghi nhầm RAM và dùng `sync2` tránh metastability cho `Run`.

## Kiểm chứng

| TB | Kiểm gì | Log |
|---|---|---|
| `tb_v2_proc` | Bộ V2-T01..T09 + địa chỉ biên `000`/`1FE` + opcode `111` (NOP, nhãn `op111`) + `rst`/`idle` + chạy chéo `prog_e2.hex`; mỗi bài đối chiếu **ISS 512 từ + chu kỳ** (`LAT_FETCH=3`, `LAT_SHORT=1`, `LAT_LONG=3`) | `results/labs_lab5_cpu_v2__tb_v2_proc.log` |
| `tb_v2_system` | `top_sys` chạy `mem/led_count.hex` (`LEDR` `0..6`, `Run=0` giữ `LEDR`, kiểm white-box RAM `07F`) | `results/labs_lab5_cpu_v2__tb_v2_system.log` |

Bổ sung: `XRAND=1` (`+verilator+rand+reset+2`, seed `1..3`) cho cả `tb_v2_proc` & `tb_v2_system` (`6/6` PASS, [xrand log](../../results/labs_cpu__xrand_check.log)); phá thử `6/6` lỗi cố ý Lab 5 bị bắt + `1` ca kiểm tương đương A7 (`st` bỏ `T5`) đạt ([mutation log](../../results/labs_cpu__mutation_check.log)).

## Kết quả

- **Sim & Lint:** `2/2` TB PASS; `make lint` `0` cảnh báo; waveform [wave_v2_proc.png](docs/wave_v2_proc.png), [wave_v2_system.png](docs/wave_v2_system.png).
- **Quartus STA (`5CSXFC6D6F31C6`, `CLOCK_50 = 20 ns`):** **`Fmax = 119.69 MHz`** (Slow 85C), setup xấu nhất **`+11.645 ns`** (Slow 85C), hold xấu nhất **`+0.155 ns`** (Fast 0C); `135` reg (`Tstep_Q` one-hot `6` FF), `1,152` mem bits, `12` pins ([lab5 sta.summary](../../results/quartus/lab5_top_sys__top_sys_v2.sta.summary)).

## Giả định & Giới hạn

- Chi tiết A1–A7 (lệch đề `ram128x9` thay IP Catalog, chứng minh bỏ `T5` vẫn ghi đúng cho `st` và lý do giữ `T5`, `mvnz` trước `add/sub`, white-box `dut.u_ram.mem`) tại [docs/notes_and_assumptions.md](docs/notes_and_assumptions.md).
- `top_sys.sdc` chỉ ràng buộc `CLOCK_50` (`2` in `Resetn`/`Run`, `9` out `LEDR` là unconstrained); chưa chụp RTL Viewer / chạy board.

Hỗ trợ AI: khung RTL ban đầu (`proc`, `ram128x9`, `top_sys.sdc`), testbench và hạ tầng kiểm thử (bản đầu), script tự động, sơ đồ. Phần hoàn thiện RTL, bảng micro-op, các quyết định thiết kế và việc đọc kết quả do tôi thực hiện; mọi kết quả được tôi chạy lại.
