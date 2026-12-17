; addf_demo.asm: system-level addf test (Lab 6): R0 starts at 1.0, each loop adds 0.75 and
; shows the 9-bit code of R0 on LEDR. Format: [8] S, [7:4] E (bias 7), [3:0] F.
; Regenerate:  python3 scripts/asm9.py labs/lab6_cpu_v3/mem/addf_demo.asm --mif labs/lab6_cpu_v3/mem/addf_demo.mif --depth 128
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
