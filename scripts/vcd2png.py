#!/usr/bin/env python3
"""Draws a waveform (PNG) from the VCD file produced by `make sim ... WAVE=1`.

Usage:
  python3 scripts/vcd2png.py wave.vcd out.png T0 T1 SIG [SIG ...]
  SIG = "<signal path>[|<label>[|<enum>]]"  (remember to quote it)
    path: the tail of the hierarchical name in the VCD, e.g. tb_e4_morse.dut.state
    enum: value -> name map, e.g. 0=IDLE,1=WAIT,2=ON,3=OFF
  T0, T1: time window to plot (ns).
Bus values are printed in binary. Requires matplotlib (pip install matplotlib).
"""
import re
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon

UNIT_PS = {"s": 1e12, "ms": 1e9, "us": 1e6, "ns": 1e3, "ps": 1, "fs": 1e-3}


def parse_vcd(path, keys):
    """Returns {key: (width, [(t_ns, value_str), ...])} for signals whose names end with key."""
    codes, data, scope, ts = {}, {}, [], 1.0
    with open(path) as f:
        lines = iter(f)
        for line in lines:
            l = line.strip()
            if l.startswith("$timescale"):
                txt = l if "$end" in l else l + next(lines)
                m = re.search(r"(\d+)\s*(s|ms|us|ns|ps|fs)", txt)
                ts = int(m.group(1)) * UNIT_PS[m.group(2)]
            elif l.startswith("$scope"):
                scope.append(l.split()[2])
            elif l.startswith("$upscope"):
                scope.pop()
            elif l.startswith("$var"):
                p = l.split()
                full = ".".join(scope + [p[4]])
                for k in keys:
                    if full == k or full.endswith("." + k):
                        codes.setdefault(p[3], []).append(k)
                        data.setdefault(k, (int(p[2]), []))
            elif l.startswith("$enddefinitions"):
                break
        t = 0.0
        for line in lines:
            l = line.strip()
            if not l:
                continue
            if l[0] == "#":
                t = int(l[1:]) * ts / 1000.0
                continue
            if l[0] in "bB":
                v, c = l[1:].split()
            elif l[0] in "01xzXZ":
                v, c = l[0], l[1:]
            else:
                continue
            for k in codes.get(c, []):
                data[k][1].append((t, v))
    missing = [k for k in keys if k not in data]
    if missing:
        sys.exit("Signals not found in the VCD: " + ", ".join(missing))
    return data


def fmt(v, w, enum):
    if any(ch in v for ch in "xXzZ"):
        return "x"
    n = int(v, 2)
    if enum:
        return enum.get(n, str(n))
    return format(n, "0%db" % w)


def draw(vcd, out, t0, t1, sigs):
    data = parse_vcd(vcd, [s[0] for s in sigs])
    n, span = len(sigs), t1 - t0
    bg = "#16181d"
    fig, ax = plt.subplots(figsize=(12, 0.55 + 0.42 * n), dpi=110)
    fig.patch.set_facecolor(bg)
    ax.set_facecolor(bg)
    ax.set_xlim(t0 - span * 0.16, t1 + span * 0.035)
    ax.set_ylim(-0.6, n - 0.05)
    ax.axis("off")
    step = [s for s in (1, 2, 5, 10, 20, 25, 50, 100, 200, 500, 1000) if span / s <= 8][0]
    g = -(-t0 // step) * step
    while g <= t1 + 1e-9:
        ax.plot([g, g], [-0.45, n - 0.45], color="#2c313a", lw=0.8, zorder=0)
        ax.text(g, n - 0.4, "%gns" % g, color="#c8ccd4", fontsize=8, ha="center", va="bottom", family="DejaVu Sans Mono")
        g += step
    for i, (key, label, enum) in enumerate(sigs):
        y = n - 1 - i
        ax.text(t0 - span * 0.15, y, label, color="#d7dae0", fontsize=9, va="center", family="DejaVu Sans Mono")
        w, ch = data[key]
        cur, seg = None, []
        for t, v in ch:
            if t <= t0:
                cur = v
            elif t <= t1:
                seg.append((t, v))
        T, V = [t0], [cur]
        for t, v in seg:
            if v != V[-1]:
                T.append(t)
                V.append(v)
        T.append(t1)
        lo, hi = y - 0.28, y + 0.28
        if w == 1 and not enum:
            xs, ys = [], []
            for k in range(len(V)):
                lev = hi if V[k] == "1" else lo
                xs += [T[k], T[k + 1]]
                ys += [lev, lev]
            ax.plot(xs, ys, color="#3ddc84", lw=1.2)
        else:
            for k in range(len(V)):
                a, b = T[k], T[k + 1]
                e = min((b - a) * 0.15, span * 0.004)
                ax.add_patch(Polygon([(a, y), (a + e, hi), (b - e, hi), (b, y), (b - e, lo), (a + e, lo)],
                                     closed=True, fill=False, edgecolor="#4aa3ff", lw=1.1))
                txt = fmt(V[k], w, enum)
                if (b - a) / span * 1000 > len(txt) * 7.2 + 6:
                    ax.text((a + b) / 2, y, txt, color="#e6e8eb", fontsize=8, ha="center", va="center", family="DejaVu Sans Mono")
    plt.subplots_adjust(left=0.01, right=0.99, top=0.98, bottom=0.02)
    fig.savefig(out, facecolor=bg)
    plt.close(fig)


def parse_sig(spec):
    parts = spec.split("|")
    key = parts[0]
    label = parts[1] if len(parts) > 1 and parts[1] else key.split(".")[-1]
    enum = None
    if len(parts) > 2 and parts[2]:
        enum = {int(a): b for a, b in (x.split("=") for x in parts[2].split(","))}
    return key, label, enum


if __name__ == "__main__":
    if len(sys.argv) < 6:
        sys.exit(__doc__)
    draw(sys.argv[1], sys.argv[2], float(sys.argv[3]), float(sys.argv[4]), [parse_sig(s) for s in sys.argv[5:]])
