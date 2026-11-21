# Exp1: phương trình flip-flop (tự suy từ state diagram của đề)

Ký hiệu: `~` là đảo, `&` là AND, `|` là OR, `w` là đầu vào, `Resetn` là reset đồng bộ tích cực thấp (SW0).
Tên bit theo đề: `y0 = A, y1 = B, ..., y8 = I`. Phương trình là đầu vào D của từng flip-flop (`y_k+` là giá trị kế tiếp).
Nguồn: tự suy; công cụ AI chỉ dùng để đối chiếu bảng chuyển trạng thái.

## Table 1: one-hot (A = `000000001`)

```
y0+ = ~Resetn
y1+ = Resetn & ~w & (y0 | y5 | y6 | y7 | y8)
y2+ = Resetn & ~w & y1
y3+ = Resetn & ~w & y2
y4+ = Resetn & ~w & (y3 | y4)
y5+ = Resetn &  w & (y0 | y1 | y2 | y3 | y4)
y6+ = Resetn &  w & y5
y7+ = Resetn &  w & y6
y8+ = Resetn &  w & (y7 | y8)
z   = y4 | y8
```

## Table 2: one-hot sửa đổi (A = `000000000`, y0 = 1 ở mọi trạng thái khác A)

Chỉ 3 phương trình đổi; các phương trình còn lại giữ nguyên như Table 1.

```
y0+ = Resetn
y1+ = Resetn & ~w & (~y0 | y5 | y6 | y7 | y8)
y5+ = Resetn &  w & (~y0 | y1 | y2 | y3 | y4)
z   = y4 | y8        (y4 chỉ lên 1 ở E, y8 chỉ lên 1 ở I nên không cần thêm y0)
```

## Khác nhau giữa hai bảng

- Table 1: state "đang ở A" là `y0`; trạng thái kế tiếp không bao giờ là A trừ khi reset nên `y0+ = ~Resetn`.
- Table 2: state "đang ở A" là `~y0`; mọi trạng thái kế tiếp (trừ lúc reset) có `y0 = 1` nên `y0+ = Resetn`.
- Table 1 phải reset để vào trạng thái hợp lệ (toàn 0 không phải trạng thái nào). Table 2 thì toàn 0 chính là A.
