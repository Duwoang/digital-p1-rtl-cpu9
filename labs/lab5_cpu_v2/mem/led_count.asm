; led_count.asm: shows a counter on LEDR (same idea as the MIF program in Lab 5 Figure 3).
; Regenerate:  python3 scripts/asm9.py labs/lab5_cpu_v2/mem/led_count.asm --mif labs/lab5_cpu_v2/mem/led_count.mif --depth 128
; DELAY is small for simulation. On the board at 50 MHz the delay must be a few hundred ms: one 9-bit delay loop is not enough,
; an outer loop is needed (exercise: write led_count_board.asm yourself).
.equ DELAY, 3
.equ LEDS, 0x080          ; A8A7 = 01 -> LED register (every address 080..0FF is the LED)
; The LED address is LEDS+main (A6..A0 = address of label main): if top_sys forgot to decode A8A7 on RAM writes,
; the st would overwrite the instruction at "main" -> the program breaks -> tb_v2_system reports FAIL.

        mvi  R0,#0        ; counter
        mvi  R1,#1
        mvi  R6,#LEDS+main
        mvi  R4,#0x07F    ; a RAM address (A8A7 = 00)
main:   st   R0,[R6]      ; LEDR <- R0
        st   R4,[R4]      ; write RAM[7F] <- 7F: if the A8A7 decode is wrong, LEDR shows 07F and the TB reports FAIL
        mvi  R2,#DELAY
        mv   R5,R7        ; R5 = address of "wait"
wait:   sub  R2,R1
        mvnz R7,R5        ; loop until R2 = 0
        add  R0,R1
        mvi  R7,#main
