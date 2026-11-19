#!/usr/bin/env bash
# Chạy mọi tb/tb_*.sv trong labs/ và cpu/. Một test PASS khi log có "ALL PASS" và không có dòng "FAIL".
# Log từng test lưu ở results/<thư mục>__<tb>.log (commit log này làm bằng chứng khi đánh dấu PASS trong STATUS.md).
set -u
cd "$(dirname "$0")/.."
mkdir -p results
pass=0; fail=0
while IFS= read -r tb; do
  d=${tb%/tb/*}
  t=$(basename "$tb" .sv)
  log="results/$(echo "$d" | tr / _)__${t}.log"
  make -s sim D="$d" T="$t" >"$log" 2>&1
  if grep -q "ALL PASS" "$log" && ! grep -q "^FAIL" "$log"; then
    echo "PASS $d/$t"; pass=$((pass+1))
  else
    echo "FAIL $d/$t  (xem $log)"; fail=$((fail+1))
  fi
done < <(find labs cpu -path '*/tb/tb_*.sv' 2>/dev/null | sort)
echo "== $pass pass, $fail fail =="
if [ $((pass+fail)) -eq 0 ]; then echo "KHÔNG TÌM THẤY TEST"; exit 1; fi
[ "$fail" -eq 0 ]
