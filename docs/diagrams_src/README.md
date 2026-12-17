# Nguồn sơ đồ (TikZ / CircuiTikZ)

Build một hình (cần TeX Live có `xelatex`, `circuitikz`, font Liberation Sans; `pdftoppm` từ poppler-utils):

```bash
cd docs/diagrams_src
xelatex diagram_e3.tex && pdftoppm -png -r 170 -singlefile diagram_e3.pdf diagram_e3
```

Rồi chép PNG vào `labs/<lab>/docs/` theo bảng dưới. `common.tex` chứa style chung.
`fsm_style.tex` chứa style sơ đồ trạng thái của Control FSM (Lab 4–6).

Quy ước chung cho mọi hình: thanh ghi = khối xanh lá có tam giác clock; khối tổ hợp = khối bo góc mang tên module; bus = nét đậm kèm vạch độ rộng; tín hiệu điều khiển = nhãn vàng nối theo tên (đúng tên trong RTL); FSM chỉ ghi điều kiện chuyển trên cung, tín hiệu ra theo từng step nằm ở `docs/microops_v*.md`. Không có chú thích văn xuôi trong hình.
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
