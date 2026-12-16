#!/usr/bin/env bash
# Chạy mọi tb/tb_*.sv trong labs/ và cpu/. Một test PASS khi log có "ALL PASS" và không có dòng "FAIL".
# Log từng test lưu ở results/<thư mục>__<tb>.log (commit log này làm bằng chứng khi đánh dấu PASS trong STATUS.md).
# Thư mục có file .wip (đang làm dở, RTL còn TODO) được bỏ qua và in SKIP; xóa .wip khi lab đã PASS.
# Sau mô phỏng: lint (verilator -Wall) mọi labs/*/rtl, log ở results/<thư mục>__lint.log.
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
  if grep -q "ALL PASS" "$log" && ! grep -q "^FAIL" "$log"; then
    echo "PASS $d/$t"; pass=$((pass+1))
  else
    echo "FAIL $d/$t  (xem $log)"; fail=$((fail+1))
  fi
done < <(find labs cpu -path '*/tb/tb_*.sv' 2>/dev/null | sort)
echo "== $pass pass, $fail fail, $skip skip =="
if [ $((pass+fail)) -eq 0 ]; then echo "KHÔNG TÌM THẤY TEST"; exit 1; fi

# Lint từng lab có rtl/*.sv (bỏ qua .wip)
lpass=0; lfail=0
while IFS= read -r d; do
  ls "$d"/rtl/*.sv >/dev/null 2>&1 || continue
  if [ -e "$d/.wip" ]; then echo "SKIP lint $d  (.wip)"; continue; fi
  log="results/$(echo "$d" | tr / _)__lint.log"
  if make -s lint D="$d" >"$log" 2>&1; then
    echo "LINT CLEAN (verilator --lint-only -Wall)" >>"$log"
    echo "PASS lint $d"; lpass=$((lpass+1))
  else
    echo "FAIL lint $d  (xem $log)"; lfail=$((lfail+1))
  fi
done < <(find labs cpu -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)
echo "== lint: $lpass pass, $lfail fail =="
[ "$fail" -eq 0 ] && [ "$lfail" -eq 0 ]
