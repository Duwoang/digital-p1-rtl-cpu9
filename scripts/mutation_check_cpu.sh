#!/usr/bin/env bash
# Checks that the Lab 4–6 testbenches catch bugs from 6 fault classes, injected into a TEMPORARY COPY of the RTL
# (the real files are never modified).
# Log: results/labs_cpu__mutation_check.log
set -u
cd "$(dirname "$0")/.."
LOG=results/labs_cpu__mutation_check.log
mkdir -p results
: >"$LOG"
bad=0

for pair in "labs/lab4_cpu_v1 tb_e1_proc" "labs/lab5_cpu_v2 tb_v2_proc" "labs/lab5_cpu_v2 tb_v2_system" "labs/lab6_cpu_v3 tb_fpu9" "labs/lab6_cpu_v3 tb_v3_proc"; do
  set -- $pair
  out=$(make -s sim D="$1" T="$2" 2>&1)
  if echo "$out" | grep -q "ALL PASS" && ! echo "$out" | grep -q "^FAIL"; then
    echo "BASELINE $1/$2: ALL PASS" | tee -a "$LOG"
  else
    echo "BASELINE $1/$2: NOT PASSING, abort" | tee -a "$LOG"; exit 1
  fi
done

mutate() {
  local cls=$1 name=$2 lab=$3 tb=$4 file=$5 expr=$6
  local tmp out nfail
  tmp=$(mktemp -d)
  cp -r "$lab/rtl" "$lab/tb" "$tmp/"
  sed -i -E "$expr" "$tmp/rtl/$file"
  if cmp -s "$lab/rtl/$file" "$tmp/rtl/$file"; then
    echo "MUTANT [$cls] $name: sed did not change the file (pattern not found)" | tee -a "$LOG"; bad=1; rm -rf "$tmp"; return
  fi
  out=$(make -s sim D="$tmp" T="$tb" 2>&1)
  nfail=$(echo "$out" | grep -c "^FAIL" || true)
  if [ "$nfail" -gt 0 ] && ! echo "$out" | grep -q "ALL PASS"; then
    echo "MUTANT [$cls] $name ($lab/$file, $tb): caught, $nfail FAIL lines" | tee -a "$LOG"
  else
    echo "MUTANT [$cls] $name ($lab/$file, $tb): NOT caught" | tee -a "$LOG"; bad=1
  fi
  rm -rf "$tmp"
}

# 1. Opcode decode
mutate "opcode"   "L4 sub uses AddSub=0"       labs/lab4_cpu_v1 tb_e1_proc   proc.sv           's/AddSub = 1'\''b1;/AddSub = 1'\''b0;/'
mutate "opcode"   "L5 mvnz always taken"       labs/lab5_cpu_v2 tb_v2_proc   proc.sv           's/if \(G != 9'\''d0\)/if (1'\''b1)/'
# 2. Bus select (Rout/Gout/DINout)
mutate "bus"      "L4 mvi without DINout"      labs/lab4_cpu_v1 tb_e1_proc   proc.sv           '/OP_MVI:/,/Done/ s/DINout = 1'\''b1;/DINout = 1'\''b0;/'
mutate "bus"      "L6 addf selects Gout=10"    labs/lab6_cpu_v3 tb_v3_proc   proc.sv           '/OP_ADDF:/,/Rin  = Xreg;/ s/Gout = 2'\''b01;/Gout = 2'\''b10;/'
# 3. Control timing (missing fetch cycle / Done in the wrong step)
mutate "timing"   "L5 fetch skips RAM wait T1" labs/lab5_cpu_v2 tb_v2_proc   proc.sv           's/T1: Tstep_D = T2;/T1: Tstep_D = T3;/'
mutate "timing"   "L4 add asserts Done in T2"   labs/lab4_cpu_v1 tb_e1_proc   proc.sv           '/T2:/,/T3:/ s/Gin[[:space:]]+= 1'\''b1;/Gin = 1'\''b1; Done = 1'\''b1;/'
# 4. Memory (missing A8A7 decode / st swaps Rx,Ry)
mutate "memory"   "L5 RAM without A8A7 decode" labs/lab5_cpu_v2 tb_v2_system top_sys.sv        's/W && \(ADDR\[8:7\] == 2'\''b00\)/W/'
mutate "memory"   "L5 st puts Ry into DOUT"    labs/lab5_cpu_v2 tb_v2_proc   proc.sv           '/OP_ST:/,/default:/ s/Rout   = Xreg;/Rout   = Yreg;/'
# 5. FPU (ov flag, left normalization)
mutate "fpu"      "L6 fpu9 ov flag stuck at 0" labs/lab6_cpu_v3 tb_fpu9      fpu9_addsub.sv    '/e_calc > 6'\''sd14/,/result = 9'\''h000;/ s/ov     = 1'\''b1;/ov     = 1'\''b0;/'
mutate "fpu"      "L6 fpu9 no left normalize"  labs/lab6_cpu_v3 tb_fpu9      fpu9_normalize.sv 's/norm_f = 4'\''\(sum\[4:0\] << lz\);/norm_f = sum[3:0];/'
# 6. Reset (FSM or W not reset)
mutate "reset"    "L5 Tstep_Q FSM not reset"   labs/lab5_cpu_v2 tb_v2_proc   proc.sv           's/Tstep_Q <= T0;/Tstep_Q <= Tstep_Q;/'
mutate "reset"    "L5 W flip-flop reset to 1"  labs/lab5_cpu_v2 tb_v2_proc   proc.sv           's/W       <= 1'\''b0;/W       <= 1'\''b1;/'
# 7. Equivalence check A7: skipping T5 for st only (T4 -> T0) still writes correctly; only *_iss_cycles differ
tmp=$(mktemp -d)
cp -r labs/lab5_cpu_v2/rtl labs/lab5_cpu_v2/tb "$tmp/"
sed -i -E 's/T4:[[:space:]]+Tstep_D = T5;/T4:      Tstep_D = (I == OP_ST) ? T0 : T5;/' "$tmp/rtl/proc.sv"
out_p=$(make -s sim D="$tmp" T=tb_v2_proc 2>&1)
n_cyc=$(echo "$out_p" | grep -c "^FAIL .*_iss_cycles" || true)
n_oth=$(echo "$out_p" | grep "^FAIL" | grep -cv "_iss_cycles" || true)
out_s=$(make -s sim D="$tmp" T=tb_v2_system 2>&1)
if [ "$n_cyc" -eq 8 ] && [ "$n_oth" -eq 0 ] && echo "$out_s" | grep -q "ALL PASS"; then
  echo "EQUIV_CHECK [timing] L5 st without T5 (T4->T0) (labs/lab5_cpu_v2/proc.sv, tb_v2_proc+sys): as expected ($n_cyc _iss_cycles lines differ, all 512 words & tb_v2_system still PASS)" | tee -a "$LOG"
else
  echo "EQUIV_CHECK [timing] L5 st without T5 (T4->T0): NOT as expected (cyc=$n_cyc oth=$n_oth)" | tee -a "$LOG"; bad=1
fi
rm -rf "$tmp"

if [ "$bad" -eq 0 ]; then echo "== 12/12 intentional bugs caught (6 fault classes) + 1 equivalence check A7 (st without T5) as expected ==" | tee -a "$LOG"; else echo "== FAILURES ==" | tee -a "$LOG"; exit 1; fi
