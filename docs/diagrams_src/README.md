# Diagram sources (TikZ / CircuiTikZ)

Build one figure (requires TeX Live with `xelatex`, `circuitikz`, the Liberation Sans font, and `pdftoppm` from poppler-utils):

```bash
cd docs/diagrams_src
xelatex diagram_e3.tex && pdftoppm -png -r 170 -singlefile diagram_e3.pdf diagram_e3
```

Then copy the PNG to `labs/<lab>/docs/` as listed below. `common.tex` holds the shared styles;
`fsm_style.tex` holds the state-diagram style for the control FSM (Labs 4–6).

Conventions for every figure: register = green block with a clock triangle; combinational block = rounded block labeled with its module name; bus = thick line with a width tick; control signal = yellow label connected by name (the exact RTL name); FSM diagrams show only transition conditions on the arcs, and the per-step outputs are listed in `docs/microops_v*.md`. No prose annotations inside figures.
`diagram_e1_table*.tex` are generated: `python3 gen_e1.py` (from the equations in `labs/lab2_fsm_morse/docs/equations.md`).
The `.pdf` files are vector graphics and look sharper than the PNGs in a report.

| Source | Image |
|---|---|
| `diagram_l1_e1_e2.tex` | `labs/lab1_accum_mult/docs/diagram_e1_e2.png` |
| `diagram_l1_e3.tex` | `labs/lab1_accum_mult/docs/diagram_e3.png` |
| `diagram_l1_e4.tex` | `labs/lab1_accum_mult/docs/diagram_e4.png` |
| `diagram_e1_table1.tex` | `labs/lab2_fsm_morse/docs/diagram_e1_table1.png` |
| `diagram_e1_table2.tex` | `labs/lab2_fsm_morse/docs/diagram_e1_table2.png` |
| `diagram_e2_fsm.tex` | `labs/lab2_fsm_morse/docs/diagram_e2_fsm.png` |
| `diagram_e3.tex` | `labs/lab2_fsm_morse/docs/diagram_e3.png` |
| `diagram_e4_fsm.tex` | `labs/lab2_fsm_morse/docs/diagram_e4_fsm.png` |
| `diagram_e4_datapath.tex` | `labs/lab2_fsm_morse/docs/diagram_e4_datapath.png` |
| `diagram_fpu8.tex` | `labs/lab3_fpu8/docs/diagram_fpu8.png` |
| `diagram_l4_v1_datapath.tex` | `labs/lab4_cpu_v1/docs/diagram_v1_datapath.png` |
| `diagram_l4_v1_fsm.tex` | `labs/lab4_cpu_v1/docs/diagram_v1_fsm.png` |
| `diagram_l4_v1_system.tex` | `labs/lab4_cpu_v1/docs/diagram_v1_system.png` |
| `diagram_l5_v2_datapath.tex` | `labs/lab5_cpu_v2/docs/diagram_v2_datapath.png` |
| `diagram_l5_v2_fsm.tex` | `labs/lab5_cpu_v2/docs/diagram_v2_fsm.png` |
| `diagram_l5_v2_system.tex` | `labs/lab5_cpu_v2/docs/diagram_v2_system.png` |
| `diagram_l6_fpu9.tex` | `labs/lab6_cpu_v3/docs/diagram_fpu9.png` |
| `diagram_l6_v3_datapath.tex` | `labs/lab6_cpu_v3/docs/diagram_v3_datapath.png` |
| `diagram_l6_v3_fsm.tex` | `labs/lab6_cpu_v3/docs/diagram_v3_fsm.png` |
| `diagram_l6_v3_system.tex` | `labs/lab6_cpu_v3/docs/diagram_v3_system.png` |
