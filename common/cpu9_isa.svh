// cpu9_isa.svh — ISA của CPU 9-bit (Lab 4/5/6), CHỈ dùng trong testbench.
// RTL tự khai báo opcode của mình (localparam trong proc.sv); TB dùng file này làm "đề bài" độc lập.
//
// Mã lệnh 9 bit: IIIXXXYYY (III = opcode, XXX = Rx, YYY = Ry).
//   000 mv   Rx,Ry     Rx <- Ry                       (Lab 4, Pre-Lab 4)
//   001 mvi  Rx,#D     Rx <- D (D ở từ kế tiếp)       (Lab 4)
//   010 add  Rx,Ry     Rx <- Rx + Ry                  (Lab 4)
//   011 sub  Rx,Ry     Rx <- Rx - Ry                  (Lab 4)
//   100 ld   Rx,[Ry]   Rx <- mem[Ry]                  (Lab 5)  ASSUMPTION: xem Table 1 Pre-Lab 5
//   101 st   Rx,[Ry]   mem[Ry] <- Rx                  (Lab 5)  ASSUMPTION
//   110 mvnz Rx,Ry     if (G != 0) Rx <- Ry           (Lab 5)  ASSUMPTION
//   111 addf Rx,Ry     Rx <- Rx +f Ry (FPU 9-bit)     (Lab 6)  "opcode duy nhất còn lại"
// 000–011 có trong text Pre-Lab 4. 100–110 là cách mã hóa của bản Intel gốc; bảng trong Pre-Lab 5 là
// hình nên CHƯA đối chiếu được. Nếu đề của bạn khác, sửa ở đây VÀ trong scripts/asm9.py (một chỗ mỗi file).
`ifndef CPU9_ISA_SVH
`define CPU9_ISA_SVH

package cpu9_isa;
  localparam logic [2:0] OP_MV   = 3'b000;
  localparam logic [2:0] OP_MVI  = 3'b001;
  localparam logic [2:0] OP_ADD  = 3'b010;
  localparam logic [2:0] OP_SUB  = 3'b011;
  localparam logic [2:0] OP_LD   = 3'b100;
  localparam logic [2:0] OP_ST   = 3'b101;
  localparam logic [2:0] OP_MVNZ = 3'b110;
  localparam logic [2:0] OP_ADDF = 3'b111;

  function automatic logic [8:0] enc(input logic [2:0] op, input int rx, input int ry);
    return {op, 3'(rx), 3'(ry)};
  endfunction
endpackage

`endif
