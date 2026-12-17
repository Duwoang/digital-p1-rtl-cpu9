#!/usr/bin/env bash
# Regenerates the Lab 2–6 waveform PNGs from VCD (run in WSL, from the repository root).
# Requires: verilator, make, python3 + matplotlib.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
run() { make -s sim D="$1" T="$2" WAVE=1 >/dev/null && mv wave.vcd "$tmp/$2.vcd"; }
run labs/lab2_fsm_morse tb_e2_fsm_bin
run labs/lab2_fsm_morse tb_e3_sr
run labs/lab2_fsm_morse tb_e4_morse
run labs/lab3_fpu8      tb_fpu8
run labs/lab4_cpu_v1    tb_e1_proc
run labs/lab4_cpu_v1    tb_e2_system
run labs/lab5_cpu_v2    tb_v2_proc
run labs/lab5_cpu_v2    tb_v2_system
run labs/lab6_cpu_v3    tb_fpu9
run labs/lab6_cpu_v3    tb_v3_system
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
D4=labs/lab4_cpu_v1/docs
$P "$tmp/tb_e1_proc.vcd" $D4/wave_v1_proc.png 0 220 \
  "tb_e1_proc.Clock|Clock" "tb_e1_proc.Resetn|Resetn" "tb_e1_proc.Run|Run" "tb_e1_proc.dut.Tstep_Q|Tstep_Q|0=T0,1=T1,2=T2,3=T3" \
  "tb_e1_proc.DIN|DIN[8:0]" "tb_e1_proc.BusWires|BusWires[8:0]" "tb_e1_proc.Done|Done"
$P "$tmp/tb_e2_system.vcd" $D4/wave_v1_system.png 0 250 \
  "tb_e2_system.MClock|MClock" "tb_e2_system.PClock|PClock" "tb_e2_system.Resetn|Resetn" "tb_e2_system.Run|Run" \
  "tb_e2_system.dut.addr|addr[4:0]" "tb_e2_system.dut.rom_data|rom_data[8:0]" "tb_e2_system.BusWires|BusWires[8:0]" "tb_e2_system.Done|Done"
D5=labs/lab5_cpu_v2/docs
$P "$tmp/tb_v2_proc.vcd" $D5/wave_v2_proc.png 0 300 \
  "tb_v2_proc.Clock|Clock" "tb_v2_proc.Resetn|Resetn" "tb_v2_proc.Run|Run" "tb_v2_proc.dut.Tstep_Q|Tstep_Q|0=T0,1=T1,2=T2,3=T3,4=T4,5=T5" \
  "tb_v2_proc.dut.IR|IR[8:0]" "tb_v2_proc.ADDR|ADDR[8:0]" "tb_v2_proc.DIN|DIN[8:0]" "tb_v2_proc.dut.BusWires|BusWires[8:0]" \
  "tb_v2_proc.dut.g_reg[0].u_r.Q|R0[8:0]" "tb_v2_proc.dut.u_pc.Q|R7/PC[8:0]" "tb_v2_proc.W|W"
$P "$tmp/tb_v2_system.vcd" $D5/wave_v2_system.png 0 4000 \
  "tb_v2_system.Clock|Clock" "tb_v2_system.Resetn|Resetn" "tb_v2_system.Run|Run" "tb_v2_system.dut.run_sync|run_sync" \
  "tb_v2_system.dut.W|W" "tb_v2_system.LEDR|LEDR[8:0]"
D6=labs/lab6_cpu_v3/docs
$P "$tmp/tb_fpu9.vcd" $D6/wave_fpu9.png 0 8 \
  "tb_fpu9.a|a[8:0]" "tb_fpu9.b|b[8:0]" "tb_fpu9.s|s" "tb_fpu9.result|result[8:0]" "tb_fpu9.z|z" "tb_fpu9.ov|ov"
$P "$tmp/tb_v3_system.vcd" $D6/wave_v3_system.png 0 6600 \
  "tb_v3_system.Clock|Clock" "tb_v3_system.Resetn|Resetn" "tb_v3_system.Run|Run" "tb_v3_system.dut.W|W" "tb_v3_system.LEDR|LEDR[8:0]"
rm -rf "$tmp"
echo "Regenerated 10 waveforms."
