#!/usr/bin/env bash
# Runs the CPU/system testbenches of Labs 4–6 (6 TBs) with truly random register initialization
# (+verilator+rand+reset+2) for 3 seeds. A run passes only if make exits 0, prints ALL PASS and has no FAIL line.
# Log: results/labs_cpu__xrand_check.log
set -u
cd "$(dirname "$0")/.."
LOG=results/labs_cpu__xrand_check.log
mkdir -p results
: >"$LOG"
make clean >/dev/null
bad=0

for pair in "labs/lab4_cpu_v1 tb_e1_proc" "labs/lab4_cpu_v1 tb_e2_system" "labs/lab5_cpu_v2 tb_v2_proc" "labs/lab5_cpu_v2 tb_v2_system" "labs/lab6_cpu_v3 tb_v3_proc" "labs/lab6_cpu_v3 tb_v3_system"; do
  set -- $pair
  for seed in 1 2 3; do
    out=$(make -s sim D="$1" T="$2" XRAND=1 SEED="$seed" 2>&1); rc=$?
    if [ "$rc" -eq 0 ] && echo "$out" | grep -q "ALL PASS" && ! echo "$out" | grep -q "^FAIL"; then
      echo "PASS $1/$2 (XRAND=1, +verilator+rand+reset+2, seed=$seed)" | tee -a "$LOG"
    else
      echo "FAIL $1/$2 (XRAND=1, +verilator+rand+reset+2, seed=$seed)" | tee -a "$LOG"
      echo "$out" >> "$LOG"
      bad=1
    fi
  done
done

make clean >/dev/null
if [ "$bad" -eq 0 ]; then
  echo "== 18/18 XRAND PASS (3 seeds x 6 TBs) ==" | tee -a "$LOG"
else
  echo "== XRAND FAILURES ==" | tee -a "$LOG"
  exit 1
fi
