; prog_e2.asm — chương trình cho ROM 32x9 của Lab 4 Exp2 (chỉ dùng mv, mvi, add, sub).
; Tạo lại .hex/.mif:  python3 scripts/asm9.py labs/lab4_cpu_v1/mem/prog_e2.asm --mif labs/lab4_cpu_v1/mem/prog_e2.mif --depth 32
; tb_e2_system tự tính giá trị kỳ vọng từ file .hex, nên có thể sửa chương trình mà không phải sửa TB.

; nạp trước các thanh ghi mà Exercise 1 (Pre-Lab 4) sẽ đọc
        mvi R0,#3
        mvi R2,#0x10
        mvi R4,#100
        mvi R5,#-1
        mvi R6,#2
        mvi R7,#0x0FF
; 7 lệnh của Pre-Lab 4 Exercise 1 (đổi sang mã máy là bài tập của Pre-Lab)
        mv  R1,R4       ; R1 = 100
        mv  R3,R2       ; R3 = 0x10
        mvi R2,#5
        mvi R4,#-6
        add R3,R7       ; 0x10 + 0xFF = 0x10F
        add R2,R0       ; 5 + 3 = 8
        sub R5,R6       ; -1 - 2 = -3 = 0x1FD
; đọc lại để thấy trên bus
        mv  R1,R1
        mv  R2,R2
        mv  R3,R3
        mv  R4,R4
        mv  R5,R5
