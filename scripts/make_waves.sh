#!/usr/bin/env bash
# Tạo lại waveform PNG của Lab 2 Exp2–4 và Lab 3 từ VCD (chạy trong WSL, từ gốc repo).
# Cần: verilator, make, python3 + matplotlib.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
run() { make -s sim D="$1" T="$2" WAVE=1 >/dev/null && mv wave.vcd "$tmp/$2.vcd"; }
run labs/lab2_fsm_morse tb_e2_fsm_bin
run labs/lab2_fsm_morse tb_e3_sr
run labs/lab2_fsm_morse tb_e4_morse
run labs/lab3_fpu8      tb_fpu8
P="python3 scripts/vcd2png.py"
D2=labs/lab2_fsm_morse/docs
$P "$tmp/tb_e2_fsm_bin.vcd" $D2/wave_e2.png 0 180 \
  "tb_e2_fsm_bin.clk|clk" "tb_e2_fsm_bin.resetn|resetn" "tb_e2_fsm_bin.w|w" "tb_e2_fsm_bin.y|y[3:0]" "tb_e2_fsm_bin.z|z"
$P "$tmp/tb_e3_sr.vcd" $D2/wave_e3.png 0 180 \
  "tb_e3_sr.clk|clk" "tb_e3_sr.resetn|resetn" "tb_e3_sr.w|w" "tb_e3_sr.q1|q1[3:0]" "tb_e3_sr.q0|q0[3:0]" "tb_e3_sr.z|z"
$P "$tmp/tb_e4_morse.vcd" $D2/wave_e4.png 250 500 \
  "tb_e4_morse.clk|CLOCK_50" "tb_e4_morse.KEY|KEY[1:0]" "tb_e4_morse.SW|SW[2:0]" \
  "tb_e4_morse.dut.state|state|0=IDLE,1=WAIT,2=ON,3=OFF" "tb_e4_morse.dut.data|data[3:0]" \
  "tb_e4_morse.dut.size|size[2:0]" "tb_e4_morse.LEDR|LEDR[1:0]"
$P "$tmp/tb_fpu8.vcd" labs/lab3_fpu8/docs/wave_fpu8.png 0 8 \
  "tb_fpu8.a|a[7:0]" "tb_fpu8.b|b[7:0]" "tb_fpu8.s|s" "tb_fpu8.result|result[7:0]" "tb_fpu8.z|z" "tb_fpu8.ov|ov"
rm -rf "$tmp"
echo "Đã tạo lại 4 waveform."
