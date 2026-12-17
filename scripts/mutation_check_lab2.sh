#!/usr/bin/env bash
# Checks that the Lab 2 Exp 1 testbenches catch bugs: the RTL is broken in a TEMPORARY COPY and the testbench must FAIL.
# The real files are never modified. Log: results/labs_lab2_fsm_morse__mutation_check.log
# Usage (WSL, from the repository root): bash scripts/mutation_check_lab2.sh
set -u
cd "$(dirname "$0")/.."
LAB=labs/lab2_fsm_morse
LOG=results/labs_lab2_fsm_morse__mutation_check.log
mkdir -p results
: >"$LOG"
bad=0

run_tb() {  # $1=dir $2=tb ; prints the simulation output
  make -s sim D="$1" T="$2" 2>&1
}

# Baseline: the original must be ALL PASS, otherwise the mutation results are meaningless
for tb in tb_e1_fsm tb_e1_fsm0; do
  out=$(run_tb "$LAB" "$tb")
  if echo "$out" | grep -q "ALL PASS" && ! echo "$out" | grep -q "^FAIL"; then
    echo "BASELINE $tb: ALL PASS" | tee -a "$LOG"
  else
    echo "BASELINE $tb: NOT PASSING, abort" | tee -a "$LOG"; exit 1
  fi
done

mutate() {  # $1=name $2=tb $3=file $4=sed-expr
  local name=$1 tb=$2 file=$3 expr=$4 tmp out nfail
  tmp=$(mktemp -d)
  cp -r "$LAB/rtl" "$LAB/tb" "$tmp/"
  sed -i -E "$expr" "$tmp/rtl/$file"
  if cmp -s "$LAB/rtl/$file" "$tmp/rtl/$file"; then
    echo "MUTANT $name: sed did not change the file (pattern not found)" | tee -a "$LOG"; bad=1; rm -rf "$tmp"; return
  fi
  out=$(make -s sim D="$tmp" T="$tb" 2>&1)
  nfail=$(echo "$out" | grep -c "^FAIL")
  if [ "$nfail" -gt 0 ] && ! echo "$out" | grep -q "ALL PASS"; then
    echo "MUTANT $name ($file, $tb): caught, $nfail FAIL lines" | tee -a "$LOG"
  else
    echo "MUTANT $name ($file, $tb): NOT caught" | tee -a "$LOG"; bad=1
  fi
  rm -rf "$tmp"
}

mutate "M1 drop y[4] from d[4]"          tb_e1_fsm  fsm_onehot.sv  '/assign d\[4\]/ s/\(y\[3\] \| y\[4\]\)/(y[3])/'
mutate "M2 drop resetn from d[2]"        tb_e1_fsm  fsm_onehot.sv  '/assign d\[2\]/ s/resetn & //'
mutate "M3 ~y[0] -> y[0] in d[5] (T2)"   tb_e1_fsm0 fsm_onehot0.sv '/assign d\[5\]/ s/~y\[0\]/y[0]/'
mutate "M4 z = y[4] (T2)"                tb_e1_fsm0 fsm_onehot0.sv 's/assign z = y\[4\] \| y\[8\];/assign z = y[4];/'

if [ "$bad" -eq 0 ]; then echo "== 4/4 mutants caught ==" | tee -a "$LOG"; else echo "== SOME MUTANTS NOT CAUGHT / ERRORS ==" | tee -a "$LOG"; exit 1; fi
