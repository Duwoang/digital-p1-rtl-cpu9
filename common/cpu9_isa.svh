// cpu9_isa.svh: ISA of the 9-bit CPU (Labs 4/5/6), used ONLY by the testbenches.
// The RTL declares its own opcodes (localparam in proc.sv); the TB uses this file as an independent spec.
//
// 9-bit instruction word: IIIXXXYYY (III = opcode, XXX = Rx, YYY = Ry).
//   000 mv   Rx,Ry     Rx <- Ry                       (Lab 4, Pre-Lab 4)
//   001 mvi  Rx,#D     Rx <- D (D in the next word)   (Lab 4)
//   010 add  Rx,Ry     Rx <- Rx + Ry                  (Lab 4)
//   011 sub  Rx,Ry     Rx <- Rx - Ry                  (Lab 4)
//   100 ld   Rx,[Ry]   Rx <- mem[Ry]                  (Lab 5)  ASSUMPTION: see Pre-Lab 5 Table 1
//   101 st   Rx,[Ry]   mem[Ry] <- Rx                  (Lab 5)  ASSUMPTION
//   110 mvnz Rx,Ry     if (G != 0) Rx <- Ry           (Lab 5)  ASSUMPTION
//   111 addf Rx,Ry     Rx <- Rx +f Ry (9-bit FPU)     (Lab 6)  "the only opcode left"
// 000–011 are given in the Pre-Lab 4 text. 100–110 follow the original Intel encoding; the Pre-Lab 5 table is
// an image and could NOT be cross-checked. If your handout differs, change it here AND in scripts/asm9.py (one place in each file).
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
