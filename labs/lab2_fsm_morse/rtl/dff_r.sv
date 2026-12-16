// dff_r — D flip-flop dùng cho FSM one-hot (Exp1). Reset nằm trong phương trình D, nên không có chân reset.
// Đổi tên từ dff sang dff_r để tránh trùng tên primitive DFF của Quartus (Warning 12018).
module dff_r (
  input  logic clk,
  input  logic d,
  output logic q
);
  always_ff @(posedge clk) q <= d;
endmodule
