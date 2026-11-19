#!/usr/bin/env bash
# Tạo khung một Lab/mini-project: rtl/, tb/, README.md (từ template).
# Dùng: bash scripts/new_lab.sh labs/lab1_accum_mult "Lab 1: accumulator + multiplier"
set -eu
cd "$(dirname "$0")/.."
d=${1:?thiếu đường dẫn thư mục, ví dụ labs/lab1_accum_mult}
title=${2:-$d}
mkdir -p "$d/rtl" "$d/tb"
if [ ! -e "$d/README.md" ]; then
  sed "s|{{TITLE}}|$title|; s|{{DIR}}|$d|" docs/templates/mini_README.md > "$d/README.md"
fi
echo "Đã tạo $d (rtl/, tb/, README.md)"
