; led_count.asm — hiển thị bộ đếm lên LEDR (cùng ý tưởng với chương trình MIF ở Lab 5 Figure 3).
; Tạo lại:  python3 scripts/asm9.py labs/lab5_cpu_v2/mem/led_count.asm --mif labs/lab5_cpu_v2/mem/led_count.mif --depth 128
; DELAY nhỏ cho mô phỏng. Khi nạp board ở 50 MHz cần trễ cỡ vài trăm ms: một vòng trễ 9 bit chưa đủ,
; phải lồng thêm vòng ngoài (bài tập: tự viết bản led_count_board.asm).
.equ DELAY, 3
.equ LEDS, 0x080          ; A8A7 = 01 -> thanh ghi LED (mọi địa chỉ 080..0FF đều là LED)
; Dùng địa chỉ LED = LEDS+main (A6..A0 = địa chỉ nhãn main): nếu top_sys quên giải mã A8A7 khi ghi RAM,
; lệnh st sẽ ghi đè chính lệnh ở "main" -> chương trình hỏng -> tb_v2_system báo FAIL.

        mvi  R0,#0        ; bộ đếm
        mvi  R1,#1
        mvi  R6,#LEDS+main
        mvi  R4,#0x07F    ; một địa chỉ RAM (A8A7 = 00)
main:   st   R0,[R6]      ; LEDR <- R0
        st   R4,[R4]      ; ghi RAM[7F] <- 7F: nếu giải mã A8A7 sai, LEDR sẽ hiện 07F và TB báo FAIL
        mvi  R2,#DELAY
        mv   R5,R7        ; R5 = địa chỉ "wait"
wait:   sub  R2,R1
        mvnz R7,R5        ; lặp tới khi R2 = 0
        add  R0,R1
        mvi  R7,#main
