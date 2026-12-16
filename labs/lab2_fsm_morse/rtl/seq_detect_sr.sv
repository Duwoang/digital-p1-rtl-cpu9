// Exp3: detector 4 bit 0 hoac 4 bit 1 bang hai thanh ghi dich + mach to hop ra z.
// Thanh ghi "1s" reset ve 4'b0000; thanh ghi "0s" reset ve 4'b1111 de z = 0 ngay sau reset.
module seq_detect_sr (
  input  logic       clk,
  input  logic       resetn,
  input  logic       w,
  output logic [3:0] q1,      // thanh ghi dung nhan 4 bit 1
  output logic [3:0] q0,      // thanh ghi dung nhan 4 bit 0
  output logic       z
);
  shift_reg4 #(.RST_VAL(4'b0000)) u_sr1 (.clk(clk), .resetn(resetn), .din(w), .q(q1));
  shift_reg4 #(.RST_VAL(4'b1111)) u_sr0 (.clk(clk), .resetn(resetn), .din(w), .q(q0));

  assign z = (&q1) | (~|q0);
endmodule
