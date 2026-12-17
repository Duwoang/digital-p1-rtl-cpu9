#!/usr/bin/env bash
# Creates the skeleton of a lab/mini-project: rtl/, tb/, README.md (from the template).
# Usage: bash scripts/new_lab.sh labs/lab1_accum_mult "Lab 1: accumulator + multiplier"
set -eu
cd "$(dirname "$0")/.."
d=${1:?missing folder path, e.g. labs/lab1_accum_mult}
title=${2:-$d}
mkdir -p "$d/rtl" "$d/tb"
if [ ! -e "$d/README.md" ]; then
  sed "s|{{TITLE}}|$title|; s|{{DIR}}|$d|" docs/templates/mini_README.md > "$d/README.md"
fi
echo "Created $d (rtl/, tb/, README.md)"
