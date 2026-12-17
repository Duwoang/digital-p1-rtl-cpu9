#!/usr/bin/env bash
# Runs every tb/tb_*.sv under labs/ and cpu/. A test PASSES only when the simulation exits with status 0,
# its log contains "ALL PASS", and the log has no line starting with "FAIL".
# Each log is saved as results/<folder>__<tb>.log (committed as evidence for PASS entries in STATUS.md).
# Folders containing a .wip file (work in progress, RTL still has TODOs) are skipped with SKIP; delete .wip once the lab passes.
# After simulation: lint (verilator -Wall) of every labs/*/rtl, logged to results/<folder>__lint.log.
set -u
cd "$(dirname "$0")/.."
mkdir -p results
pass=0; fail=0; skip=0
while IFS= read -r tb; do
  d=${tb%/tb/*}
  t=$(basename "$tb" .sv)
  if [ -e "$d/.wip" ]; then
    echo "SKIP $d/$t  (.wip)"; skip=$((skip+1)); continue
  fi
  log="results/$(echo "$d" | tr / _)__${t}.log"
  make -s sim D="$d" T="$t" >"$log" 2>&1
  rc=$?
  if [ "$rc" -eq 0 ] && grep -q "ALL PASS" "$log" && ! grep -q "^FAIL" "$log"; then
    echo "PASS $d/$t"; pass=$((pass+1))
  else
    echo "FAIL $d/$t  (exit=$rc, see $log)"; fail=$((fail+1))
  fi
done < <(find labs cpu -path '*/tb/tb_*.sv' 2>/dev/null | sort)
echo "== $pass pass, $fail fail, $skip skip =="
if [ $((pass+fail)) -eq 0 ]; then echo "NO TESTS FOUND"; exit 1; fi

# Lint every lab that has rtl/*.sv (skip .wip)
lpass=0; lfail=0
while IFS= read -r d; do
  ls "$d"/rtl/*.sv >/dev/null 2>&1 || continue
  if [ -e "$d/.wip" ]; then echo "SKIP lint $d  (.wip)"; continue; fi
  log="results/$(echo "$d" | tr / _)__lint.log"
  if make -s lint D="$d" >"$log" 2>&1; then
    echo "LINT CLEAN (verilator --lint-only -Wall)" >>"$log"
    echo "PASS lint $d"; lpass=$((lpass+1))
  else
    echo "FAIL lint $d  (see $log)"; lfail=$((lfail+1))
  fi
done < <(find labs cpu -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)
echo "== lint: $lpass pass, $lfail fail =="
[ "$fail" -eq 0 ] && [ "$lfail" -eq 0 ]
