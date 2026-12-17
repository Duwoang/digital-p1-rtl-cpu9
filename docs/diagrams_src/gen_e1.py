# Generates diagram_e1_table1.tex / diagram_e1_table2.tex from the equations in labs/lab2_fsm_morse/docs/equations.md
def rows(table):
    nA = '\\overline{y_0}' if table == 2 else 'y_0'
    R = []
    R.append(('y0', 'buf' if table == 2 else 'not', ['\\mathrm{resetn}'], None))
    R.append(('y1', 'and', ['\\mathrm{resetn}', '\\overline{w}'], [nA, 'y_5', 'y_6', 'y_7', 'y_8']))
    R.append(('y2', 'and', ['\\mathrm{resetn}', '\\overline{w}', 'y_1'], None))
    R.append(('y3', 'and', ['\\mathrm{resetn}', '\\overline{w}', 'y_2'], None))
    R.append(('y4', 'and', ['\\mathrm{resetn}', '\\overline{w}'], ['y_3', 'y_4']))
    R.append(('y5', 'and', ['\\mathrm{resetn}', 'w'], [nA, 'y_1', 'y_2', 'y_3', 'y_4']))
    R.append(('y6', 'and', ['\\mathrm{resetn}', 'w', 'y_5'], None))
    R.append(('y7', 'and', ['\\mathrm{resetn}', 'w', 'y_6'], None))
    R.append(('y8', 'and', ['\\mathrm{resetn}', 'w'], ['y_7', 'y_8']))
    return R

def gen(table):
    changed = {'y0', 'y1', 'y5'} if table == 2 else set()
    o = [r"""\documentclass[border=10pt]{standalone}
\input{common.tex}
\begin{document}
\begin{circuitikz}[font=\small]
\tikzset{inl/.style={font=\small, anchor=east}}
"""]
    dy = 2.0
    for i, (y, kind, ins, orin) in enumerate(rows(table)):
        Y = -i * dy
        if y in changed:
            o.append(r"\fill[yellow!14] (-1.6,%.2f) rectangle (10.4,%.2f);" % (Y + 0.9, Y - 1.08))
        # FF
        o.append(r"\node[draw, line width=0.9pt, fill=blue!4, minimum width=1.1cm, minimum height=1.2cm] (F%d) at (7.6,%.2f) {};" % (i, Y))
        o.append(r"\node[lbl, anchor=mid west] at ($(F%d.west)+(0.03,0.25)$) {D};" % i)
        o.append(r"\node[lbl, anchor=mid east] at ($(F%d.east)+(-0.03,0.25)$) {Q};" % i)
        o.append(r"\draw[line width=0.8pt] ($(F%d.west)+(0,-0.12)$) -- ($(F%d.west)+(0.2,-0.27)$) -- ($(F%d.west)+(0,-0.42)$);" % (i, i, i))
        o.append(r"\draw[wire] ($(F%d.west)+(0,-0.27)$) -- ++(-0.35,0) node[note, left] {clk};" % i)
        o.append(r"\draw[wire] ($(F%d.east)+(0,0.25)$) -- ++(0.7,0) node[right] {$y_%s$};" % (i, y[1]))
        D = r"($(F%d.west)+(0,0.25)$)" % i
        if kind in ('not', 'buf'):
            if kind == 'not':
                o.append(r"\node[not port] (G%d) at (5.4,%.2f) {};" % (i, Y + 0.25))
                o.append(r"\draw[wire] (G%d.out) -- %s;" % (i, D))
                o.append(r"\draw[wire] (G%d.in) -- ++(-0.4,0) node[inl] {resetn};" % i)
            else:
                o.append(r"\draw[wire] (4.0,%.2f) node[inl] {resetn} -- %s;" % (Y + 0.25, D))
            continue
        n = len(ins) + (1 if orin else 0)
        o.append(r"\node[and port, number inputs=%d] (G%d) at (5.4,%.2f) {};" % (n, i, Y + 0.25))
        o.append(r"\draw[wire] (G%d.out) -- %s;" % (i, D))
        for k, s in enumerate(ins, start=1):
            o.append(r"\draw[wire] (G%d.in %d) -- ++(-0.5,0) node[inl] {$%s$};" % (i, k, s))
        if orin:
            m = len(orin)
            o.append(r"\node[or port, number inputs=%d, yscale=%s] (O%d) at (2.4,%.2f) {};" % (m, "1.45" if m > 2 else "1", i, Y + 0.25 - 0.35))
            o.append(r"\draw[wire] (O%d.out) -| ($(G%d.in %d)+(-0.4,0)$) -- (G%d.in %d);" % (i, i, n, i, n))
            for k, s in enumerate(orin, start=1):
                o.append(r"\draw[wire] (O%d.in %d) -- ++(-0.35,0) node[inl, font=\footnotesize] {$%s$};" % (i, k, s))
    # z
    Y = -9 * dy
    o.append(r"\node[or port] (Z) at (5.4,%.2f) {};" % Y)
    o.append(r"\draw[wire] (Z.in 1) -- ++(-0.5,0) node[inl] {$y_4$};")
    o.append(r"\draw[wire] (Z.in 2) -- ++(-0.5,0) node[inl] {$y_8$};")
    o.append(r"\draw[wire] (Z.out) -- ++(3.6,0) node[right] {$z$};")
    o.append(r"\end{circuitikz}" + "\n" + r"\end{document}")
    open('diagram_e1_table%d.tex' % table, 'w').write("\n".join(o))
gen(1); gen(2)
