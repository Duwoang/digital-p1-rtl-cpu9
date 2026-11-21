// Exp3: detector 4 bit 0 hoặc 4 bit 1 bằng hai thanh ghi dịch (Figure 4) + mạch tổ hợp ra z.
// KHUNG: điền mạch tổ hợp z, và nếu cần đổi giá trị reset của thanh ghi "0s" (xem README OPEN).
// Câu hỏi của đề: có thể dùng chỉ MỘT thanh ghi dịch 4 bit không? Giải thích.
module seq_detect_sr (
  input  logic       clk,
  input  logic       resetn,
  input  logic       w,
  output logic [3:0] q1,      // thanh ghi dùng nhận 4 bit 1
  output logic [3:0] q0,      // thanh ghi dùng nhận 4 bit 0
  output logic       z
);
  shift_reg4 u_sr1 (.clk(clk), .resetn(resetn), .din(w), .q(q1));
  shift_reg4 u_sr0 (.clk(clk), .resetn(resetn), .din(w), .q(q0));

  assign z = 1'b0;   // TODO: mạch tổ hợp từ q1, q0
endmodule
