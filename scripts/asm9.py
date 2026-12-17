#!/usr/bin/env python3
"""asm9.py: small assembler for the 9-bit CPU (Labs 4/5/6). One .asm file -> .hex (Verilator $readmemh) and .mif (Quartus).

Usage (from the repository root):
  python3 scripts/asm9.py labs/lab5_cpu_v2/mem/led_count.asm                 # writes .hex next to the .asm
  python3 scripts/asm9.py prog.asm --mif prog.mif --depth 128                # also writes a .mif for Quartus
  python3 scripts/asm9.py prog.asm -D DELAY=3                                # override a constant while assembling

Syntax (one instruction per line; comments after ';' or '%' or '//'):
  label:                         label = address of the next word
  .equ NAME, value               constant (can be overridden with -D NAME=...)
  .org addr                      set the current address
  .word value                    one 9-bit data word
  mv   Rx,Ry     mvi  Rx,#D      add  Rx,Ry     sub  Rx,Ry
  ld   Rx,[Ry]   st   Rx,[Ry]    mvnz Rx,Ry     addf Rx,Ry
Numbers: 13, -6, 0x1FF, 0b101, 0o17, a label, an .equ name, or a sum A+B. Negative numbers use 9-bit two's complement.

Opcodes must match common/cpu9_isa.svh (ld/st/mvnz/addf are ASSUMPTIONS, see that file).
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
        raise AsmError(f"line {lineno}: invalid register '{tok}'")
    return int(m.group(1))


def parse_value(tok, symbols, lineno):
    tok = tok.strip().lstrip("#").strip()
    v = 0
    for part in tok.split("+"):          # allow a simple sum: LEDS+main
        part = part.strip()
        if part in symbols:
            v += symbols[part]
        else:
            try:
                v += int(part, 0)
            except ValueError:
                raise AsmError(f"line {lineno}: cannot parse value '{part}'")
    if not -256 <= v <= 511:
        raise AsmError(f"line {lineno}: value {v} does not fit in 9 bits")
    return v & MASK


def assemble(text, defines):
    lines = text.splitlines()
    symbols = {}
    # pass 1: labels and .equ
    addr = 0
    for n, raw in enumerate(lines, 1):
        line = strip_comment(raw)
        while (m := re.match(r"([A-Za-z_]\w*)\s*:(.*)", line)):
            name, line = m.group(1), m.group(2).strip()
            if name in symbols:
                raise AsmError(f"line {n}: duplicate label '{name}'")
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
            raise AsmError(f"line {n}: unknown instruction '{op}'")
    symbols.update(defines)  # -D overrides .equ
    # pass 2: code generation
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
                raise AsmError(f"line {n}: address {addr} written twice")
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
                raise AsmError(f"line {n}: mvi needs 2 operands")
            rx = parse_reg(args[0], n)
            put((OPCODES["mvi"] << 6) | (rx << 3), src)
            put(parse_value(args[1], symbols, n), "  (immediate)")
        else:
            if len(args) != 2:
                raise AsmError(f"line {n}: '{op}' needs 2 operands")
            rx, ry = parse_reg(args[0], n), parse_reg(args[1], n)
            put((OPCODES[op] << 6) | (rx << 3) | ry, src)
    return words


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("asm")
    ap.add_argument("-o", "--hex", help="output .hex file (default: same name as the .asm)")
    ap.add_argument("--mif", help="output .mif file for Quartus (optional)")
    ap.add_argument("--depth", type=int, default=128, help="memory depth in words for the .mif (default 128)")
    ap.add_argument("-D", action="append", default=[], metavar="NAME=VALUE", help="override an .equ constant")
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
        sys.exit("asm9: empty program")
    last = max(words)
    if a.mif and last >= a.depth:
        sys.exit(f"asm9: program reaches address {last}, exceeding depth {a.depth}")

    hex_path = a.hex or re.sub(r"\.asm$", "", a.asm) + ".hex"
    with open(hex_path, "w", encoding="utf-8") as f:
        f.write(f"// generated by scripts/asm9.py from {a.asm}; do not edit by hand\n")
        for ad in range(last + 1):
            w, note = words.get(ad, (0, "(empty)"))
            f.write(f"{w:03x}  // {ad:3d}: {note}\n")
    if a.mif:
        with open(a.mif, "w", encoding="utf-8") as f:
            f.write(f"-- generated by scripts/asm9.py from {a.asm}\n")
            f.write(f"WIDTH=9;\nDEPTH={a.depth};\nADDRESS_RADIX=UNS;\nDATA_RADIX=BIN;\n\nCONTENT BEGIN\n")
            f.write(f"\t[0..{a.depth - 1}] : 000000000;\n")
            for ad in sorted(words):
                w, note = words[ad]
                f.write(f"\t{ad} : {w:09b};  -- {note}\n")
            f.write("END;\n")
    print(f"asm9: {len(words)} words (addresses 0..{last}) -> {hex_path}" + (f", {a.mif}" if a.mif else ""))


if __name__ == "__main__":
    main()
