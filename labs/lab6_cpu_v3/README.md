# Lab 6: CPU V3, Tích hợp FPU 9-bit & Lệnh `addf`

Tích hợp `fpu9_addsub` (`1.F × 2^(E−7)`) vào CPU V2 qua opcode `111` (`addf`), đồng thời đo rõ cái giá về tốc độ (`Fmax` giảm do đường găng đi qua FPU tổ hợp).

## Thiết kế

- **FPU 9-bit (`rtl/fpu9_*.sv`):** thuần tổ hợp `0` reg; **CPU V3 (`rtl/proc.sv`):** thêm thanh ghi `AF`/`GF`, `AddSubF = 0` từ FSM và `Gout[1:0]` (`10=G`, `01=GF`).
- Sơ đồ & micro-op: [diagram_fpu9.png](docs/diagram_fpu9.png), [diagram_v3_datapath.png](docs/diagram_v3_datapath.png), [diagram_v3_fsm.png](docs/diagram_v3_fsm.png), [diagram_v3_system.png](docs/diagram_v3_system.png), [microops_v3.md](docs/microops_v3.md).
- **Điều rút ra:** thêm khối số học tổ hợp vào vòng thực thi 1 chu kỳ (`T4`) làm đường găng kéo dài qua `IR → Rout → BusWires → fpu9_addsub → GF`; muốn tăng `Fmax` có thể pipeline FPU (giữa align và normalize) hoặc chốt cả 2 toán hạng vào thanh ghi trước FPU để đường găng không đi qua bus.

## Kiểm chứng

| TB | Kiểm gì | Log |
|---|---|---|
| `tb_fpu9` | `8` vector tay + vét cạn `524,288` tổ hợp so với `common/fpu9_model.svh` | `results/labs_lab6_cpu_v3__tb_fpu9.log` |
| `tb_v3_proc` | Toàn bộ bộ V2 (regression) + `addf` (ca tràn `0EF+0EF -> 000`, ngẫu nhiên, `add` & `mvnz` sau `addf`) + **ISS 512 từ & chu kỳ** | `results/labs_lab6_cpu_v3__tb_v3_proc.log` |
| `tb_v3_system` | `top_sys` chạy `mem/addf_demo.hex`: `LEDR = 07C, 084, 08A, 090, 093, 096` (`1.75 → 5.5`) | `results/labs_lab6_cpu_v3__tb_v3_system.log` |

Bổ sung: `XRAND=1` (`+verilator+rand+reset+2`, seed `1..3`) cho `tb_v3_proc` & `tb_v3_system` (`6/6` PASS, [xrand log](../../results/labs_cpu__xrand_check.log)); phá thử `3/3` đột biến Lab 6 bị bắt ([mutation log](../../results/labs_cpu__mutation_check.log)).

## Kết quả

- **Sim & Lint:** `tb_fpu9` (`ok=457128 zero=1024 ov=63488 uf=2648 mismatch=0`), `tb_v3_proc`, `tb_v3_system` PASS; `make lint` `0` cảnh báo; waveform [wave_fpu9.png](docs/wave_fpu9.png), [wave_v3_system.png](docs/wave_v3_system.png).
- **Quartus STA (`5CSXFC6D6F31C6`, `CLOCK_50 = 20 ns`):** **`Fmax = 58.52 MHz`** (Slow 85C), setup xấu nhất **`+2.913 ns`** (Slow 85C, delay `16.823 ns`), hold xấu nhất **`+0.171 ns`** (Fast 0C); `153` reg, `1,152` mem bits, `12` pins ([critical_path.txt](../../results/quartus/lab6_top_sys__critical_path.txt)).

## Giả định & Giới hạn

- Chính sách bit-level (`GUARD=0`, `E_MAX=14`, tràn trên ghi `9'h000`, `mvnz` chỉ xét `G`), vector tay & phân tích đường găng tại [docs/notes_and_assumptions.md](docs/notes_and_assumptions.md).
- Không theo IEEE 754; `top_sys.sdc` chưa ràng buộc `Resetn`/`Run`/`LEDR`; chưa chụp RTL Viewer / chạy board.

Hỗ trợ AI: khung RTL ban đầu (`proc`, `ram128x9`, `top_sys.sdc`), testbench và hạ tầng kiểm thử (bản đầu), script tự động, sơ đồ. Phần hoàn thiện RTL (FPU 9-bit, CPU V3), bảng micro-op, các quyết định thiết kế và việc đọc kết quả do tôi thực hiện; mọi kết quả được tôi chạy lại.
