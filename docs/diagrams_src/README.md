# Nguồn sơ đồ (TikZ / CircuiTikZ)

Build một hình (cần TeX Live có `xelatex`, `circuitikz`, font Liberation Sans; `pdftoppm` từ poppler-utils):

```bash
cd docs/diagrams_src
xelatex diagram_e3.tex && pdftoppm -png -r 170 -singlefile diagram_e3.pdf diagram_e3
```

Rồi chép PNG vào `labs/<lab>/docs/`. `common.tex` chứa style chung (bus, độ rộng bus, khối).
File `.pdf` là vector, dùng trực tiếp trong báo cáo LaTeX/Word sẽ nét hơn PNG.

| Nguồn | Ảnh |
|---|---|
| `diagram_e2_fsm.tex` | `labs/lab2_fsm_morse/docs/diagram_e2_fsm.png` |
| `diagram_e3.tex` | `labs/lab2_fsm_morse/docs/diagram_e3.png` |
| `diagram_e4_fsm.tex` | `labs/lab2_fsm_morse/docs/diagram_e4_fsm.png` |
| `diagram_e4_datapath.tex` | `labs/lab2_fsm_morse/docs/diagram_e4_datapath.png` |
| `diagram_fpu8.tex` | `labs/lab3_fpu8/docs/diagram_fpu8.png` |
