// dff — D flip-flop dùng cho FSM one-hot (Exp1). Reset nằm trong phương trình D, nên không có chân reset.
module dff (
  input  logic clk,
  input  logic d,
  output logic q
);
  always_ff @(posedge clk) q <= d;
endmodule
