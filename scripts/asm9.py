#!/usr/bin/env python3
"""asm9.py — assembler nhỏ cho CPU 9-bit (Lab 4/5/6). Một file .asm -> .hex (Verilator $readmemh) và .mif (Quartus).

Dùng (từ gốc repo):
  python3 scripts/asm9.py labs/lab5_cpu_v2/mem/led_count.asm                 # tạo .hex cạnh file .asm
  python3 scripts/asm9.py prog.asm --mif prog.mif --depth 128                # thêm .mif cho Quartus
  python3 scripts/asm9.py prog.asm -D DELAY=3                                # thay hằng số khi assemble

Cú pháp (mỗi dòng một lệnh; chú thích sau ';' hoặc '%' hoặc '//'):
  label:                         nhãn = địa chỉ của từ kế tiếp
  .equ NAME, value               hằng số (có thể bị -D NAME=... ghi đè)
  .org addr                      đặt địa chỉ hiện tại
  .word value                    một từ dữ liệu 9 bit
  mv   Rx,Ry     mvi  Rx,#D      add  Rx,Ry     sub  Rx,Ry
  ld   Rx,[Ry]   st   Rx,[Ry]    mvnz Rx,Ry     addf Rx,Ry
Số: 13, -6, 0x1FF, 0b101, 0o17, nhãn, tên .equ, hoặc tổng A+B. Số âm lấy bù 2 trên 9 bit.

Opcode phải khớp common/cpu9_isa.svh (ld/st/mvnz/addf là ASSUMPTION, xem file đó).
"""
import argparse
import re
import sys

OPCODES = {"mv": 0b000, "mvi": 0b001, "add": 0b010, "sub": 0b011,
           "ld": 0b100, "st": 0b101, "mvnz": 0b110, "addf": 0b111}
MASK = 0x1FF


class AsmError(Exception):
    pass


def strip_comment(line):
    for mark in (";", "%", "//"):
        i = line.find(mark)
        if i >= 0:
            line = line[:i]
    return line.strip()


def parse_reg(tok, lineno):
    m = re.fullmatch(r"\[?\s*[rR]([0-7])\s*\]?", tok.strip())
    if not m:
        raise AsmError(f"dòng {lineno}: thanh ghi không hợp lệ '{tok}'")
    return int(m.group(1))


def parse_value(tok, symbols, lineno):
    tok = tok.strip().lstrip("#").strip()
    v = 0
    for part in tok.split("+"):          # cho phép tổng đơn giản: LEDS+main
        part = part.strip()
        if part in symbols:
            v += symbols[part]
        else:
            try:
                v += int(part, 0)
            except ValueError:
                raise AsmError(f"dòng {lineno}: không hiểu giá trị '{part}'")
    if not -256 <= v <= 511:
        raise AsmError(f"dòng {lineno}: giá trị {v} không vừa 9 bit")
    return v & MASK


def assemble(text, defines):
    lines = text.splitlines()
    symbols = {}
    # lượt 1: nhãn và .equ
    addr = 0
    for n, raw in enumerate(lines, 1):
        line = strip_comment(raw)
        while (m := re.match(r"([A-Za-z_]\w*)\s*:(.*)", line)):
            name, line = m.group(1), m.group(2).strip()
            if name in symbols:
                raise AsmError(f"dòng {n}: nhãn '{name}' bị trùng")
            symbols[name] = addr
        if not line:
            continue
        op, _, rest = line.partition(" ")
        op = op.lower()
        if op == ".equ":
            name, _, val = rest.partition(",")
            symbols[name.strip()] = int(val.strip(), 0)
        elif op == ".org":
            addr = int(rest.strip(), 0)
        elif op == ".word" or op in ("mv", "add", "sub", "ld", "st", "mvnz", "addf"):
            addr += 1
        elif op == "mvi":
            addr += 2
        else:
            raise AsmError(f"dòng {n}: lệnh lạ '{op}'")
    symbols.update(defines)  # -D ghi đè .equ
    # lượt 2: sinh mã
    words = {}
    addr = 0
    for n, raw in enumerate(lines, 1):
        line = strip_comment(raw)
        line = re.sub(r"^([A-Za-z_]\w*\s*:\s*)+", "", line)
        if not line:
            continue
        op, _, rest = line.partition(" ")
        op = op.lower()
        args = [a.strip() for a in rest.split(",")] if rest.strip() else []
        src = line

        def put(w, note):
            nonlocal addr
            if addr in words:
                raise AsmError(f"dòng {n}: địa chỉ {addr} bị ghi hai lần")
            words[addr] = (w & MASK, note)
            addr += 1

        if op == ".equ":
            continue
        if op == ".org":
            addr = int(rest.strip(), 0)
        elif op == ".word":
            put(parse_value(args[0], symbols, n), src)
        elif op == "mvi":
            if len(args) != 2:
                raise AsmError(f"dòng {n}: mvi cần 2 toán hạng")
            rx = parse_reg(args[0], n)
            put((OPCODES["mvi"] << 6) | (rx << 3), src)
            put(parse_value(args[1], symbols, n), "  (immediate)")
        else:
            if len(args) != 2:
                raise AsmError(f"dòng {n}: '{op}' cần 2 toán hạng")
            rx, ry = parse_reg(args[0], n), parse_reg(args[1], n)
            put((OPCODES[op] << 6) | (rx << 3) | ry, src)
    return words


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("asm")
    ap.add_argument("-o", "--hex", help="file .hex ra (mặc định: cùng tên với .asm)")
    ap.add_argument("--mif", help="file .mif ra cho Quartus (tùy chọn)")
    ap.add_argument("--depth", type=int, default=128, help="số từ của bộ nhớ trong .mif (mặc định 128)")
    ap.add_argument("-D", action="append", default=[], metavar="NAME=VALUE", help="ghi đè hằng .equ")
    a = ap.parse_args()

    defines = {}
    for d in a.D:
        k, _, v = d.partition("=")
        defines[k] = int(v, 0)
    try:
        with open(a.asm, encoding="utf-8") as f:
            words = assemble(f.read(), defines)
    except AsmError as e:
        sys.exit(f"asm9: {e}")
    if not words:
        sys.exit("asm9: chương trình rỗng")
    last = max(words)
    if a.mif and last >= a.depth:
        sys.exit(f"asm9: chương trình dài tới địa chỉ {last}, vượt depth {a.depth}")

    hex_path = a.hex or re.sub(r"\.asm$", "", a.asm) + ".hex"
    with open(hex_path, "w", encoding="utf-8") as f:
        f.write(f"// sinh bởi scripts/asm9.py từ {a.asm} — đừng sửa tay\n")
        for ad in range(last + 1):
            w, note = words.get(ad, (0, "(trống)"))
            f.write(f"{w:03x}  // {ad:3d}: {note}\n")
    if a.mif:
        with open(a.mif, "w", encoding="utf-8") as f:
            f.write(f"-- sinh bởi scripts/asm9.py từ {a.asm}\n")
            f.write(f"WIDTH=9;\nDEPTH={a.depth};\nADDRESS_RADIX=UNS;\nDATA_RADIX=BIN;\n\nCONTENT BEGIN\n")
            f.write(f"\t[0..{a.depth - 1}] : 000000000;\n")
            for ad in sorted(words):
                w, note = words[ad]
                f.write(f"\t{ad} : {w:09b};  -- {note}\n")
            f.write("END;\n")
    print(f"asm9: {len(words)} từ (địa chỉ 0..{last}) -> {hex_path}" + (f", {a.mif}" if a.mif else ""))


if __name__ == "__main__":
    main()
