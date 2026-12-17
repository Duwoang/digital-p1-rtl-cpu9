// dff_r: D flip-flop for the one-hot FSM (Exp1). The reset is part of the D equations, so there is no reset pin.
// Renamed from dff to dff_r to avoid the Quartus DFF primitive name (Warning 12018).
module dff_r (
  input  logic clk,
  input  logic d,
  output logic q
);
  always_ff @(posedge clk) q <= d;
endmodule
