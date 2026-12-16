# Nguồn sơ đồ (TikZ / CircuiTikZ)

Build một hình (cần TeX Live có `xelatex`, `circuitikz`, font Liberation Sans; `pdftoppm` từ poppler-utils):

```bash
cd docs/diagrams_src
xelatex diagram_e3.tex && pdftoppm -png -r 170 -singlefile diagram_e3.pdf diagram_e3
```

Rồi chép PNG vào `labs/<lab>/docs/` theo bảng dưới. `common.tex` chứa style chung.
`diagram_e1_table*.tex` sinh tự động: `python3 gen_e1.py` (từ phương trình trong `labs/lab2_fsm_morse/docs/equations.md`).
File `.pdf` là vector, chèn vào báo cáo sẽ nét hơn PNG.

| Nguồn | Ảnh |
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
