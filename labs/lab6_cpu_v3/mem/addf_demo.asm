; addf_demo.asm — chương trình kiểm addf trên hệ thống (Lab 6): R0 bắt đầu 1.0, mỗi vòng cộng 0.75 và
; hiển thị mã 9 bit của R0 lên LEDR. Định dạng: [8] S, [7:4] E (bias 7), [3:0] F.
; Tạo lại:  python3 scripts/asm9.py labs/lab6_cpu_v3/mem/addf_demo.asm --mif labs/lab6_cpu_v3/mem/addf_demo.mif --depth 128
.equ DELAY, 3
.equ LEDS, 0x080

        mvi  R0,#0x070    ; 1.0
        mvi  R1,#0x068    ; 0.75
        mvi  R3,#1
        mvi  R6,#LEDS
main:   addf R0,R1
        st   R0,[R6]
        mvi  R2,#DELAY
        mv   R5,R7
wait:   sub  R2,R3
        mvnz R7,R5
        mvi  R7,#main
