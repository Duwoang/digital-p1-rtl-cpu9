# Lab 1: Accumulator, Multiplier & ALU

Xây dựng các khối datapath nền tảng (`fa` → `adder_n` → `mult8`, thanh ghi/pipeline `accum8`, `reg_mult8`, `alu8`) trước khi bước sang FSM và CPU 9 bit.

## Thiết kế

- Khối chính: `rtl/accum8.sv` (reset async, `c_q`/`v_q`), `rtl/reg_mult8.sv` (enable `ea`/`eb`, latency 3 xung, reset sync), `rtl/alu8.sv` (`sel` add/sub/mul, latency 2 chu kỳ), `rtl/hex7seg.sv`.
- Sơ đồ: [diagram_e1_e2.png](docs/diagram_e1_e2.png), [diagram_e3.png](docs/diagram_e3.png), [diagram_e4.png](docs/diagram_e4.png) (nguồn `docs/diagrams_src/`).
- **Điều rút ra:** tách bạch carry không dấu (`c[N]`) và signed overflow (`c[N] ^ c[N-1]`), dùng bù 2 (`~B + 1`) cho phép trừ và phân biệt reset đồng bộ/bất đồng bộ bằng `always_ff`.

## Kiểm chứng

| TB | Kiểm gì | Log |
|---|---|---|
| `tb_adder_n`, `tb_mult8` | Vét cạn cộng 4/8 bit (`tb_adder_n`) và `65,536` cặp nhân `8×8` (`tb_mult8`) | `results/labs_lab1_accum_mult__tb_adder_n.log`, `...__tb_mult8.log` |
| `tb_e1_accum`, `tb_e2_addsub` | 4 tổ hợp carry/overflow, reset async giữa chừng (T12), `300–400` ca ngẫu nhiên | `results/labs_lab1_accum_mult__tb_e1_accum.log`, `...__tb_e2_addsub.log` |
| `tb_e3_regmult`, `tb_e4_alu`, `tb_hex7seg` | Enable `ea`/`eb`, reset sync, `add`/`sub`/`mul` 2 chu kỳ, bảng 7 đoạn | `results/labs_lab1_accum_mult__tb_e3_regmult.log`, `...__tb_e4_alu.log`, `...__tb_hex7seg.log` |

Phá thử (trên bản sao tạm): bỏ `^ c[N-1]` ở `ovf` → `tb_adder_n` FAIL; bỏ `or negedge rst_n` ở `accum8` → `tb_e1_accum` T12 FAIL.

## Kết quả

- **Sim & Lint:** `7/7` testbench PASS (`make sim D=labs/lab1_accum_mult T=<tb>`); `make lint` `0` cảnh báo (`results/labs_lab1_accum_mult__lint.log`).
- **Waveform:** `docs/wave_e1.png`, `docs/wave_e2.png`, `docs/wave_e3.png`, `docs/wave_e3_reset.png`, `docs/wave_e4.png` (chi tiết trong [docs/notes_and_waves.md](docs/notes_and_waves.md)).
- **Quartus (`5CSXFC6D6F31C6`):** `accum8` (`18` reg, `19` ALUT, `29` pins), `reg_mult8` (`32` reg, `141` ALUT, `44` pins), `alu8` (`35` reg, `180` ALUT, `37` pins) — `0` lỗi ([results/quartus/README.md](../../results/quartus/README.md)).

## Giả định & Giới hạn

- Các lựa chọn mở (vai trò `a_q`, `c_q` khi trừ, định dạng kết quả `alu8`, reset đồng bộ ở ALU) ghi tại [docs/notes_and_waves.md](docs/notes_and_waves.md).
- Chỉ mô phỏng chức năng (Verilator 5.020) và tổng hợp Quartus A&S; chưa chụp RTL Viewer, chưa đối chiếu manual chân board DE10-Standard.

Hỗ trợ AI: testbench và hạ tầng kiểm thử (bản đầu), script tự động, sơ đồ. RTL tham khảo bản mẫu, tự đọc hiểu và kiểm chứng; mọi kết quả được tôi chạy lại.
