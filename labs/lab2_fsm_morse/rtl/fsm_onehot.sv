// Exp1, Table 1: FSM one-hot, 9 flip-flop y8..y0 (y0 = A ... y8 = I).

module fsm_onehot (
  input  logic       clk,
  input  logic       resetn,   // SYNCHRONOUS active-low reset (SW0 on the board)
  input  logic       w,        // data input (SW1)
  output logic [8:0] y,        // current state: y[0]=A, y[1]=B, ..., y[8]=I
  output logic       z         // LEDR9
);
  logic [8:0] d;               // D input of each flip-flop = next state

  assign d[0] = ~resetn;
  assign d[1] = resetn & ~w & (y[0] | y[5] | y[6] | y[7] | y[8]);
  assign d[2] = resetn & ~w & y[1];
  assign d[3] = resetn & ~w & y[2];
  assign d[4] = resetn & ~w & (y[3] | y[4]);
  assign d[5] = resetn &  w & (y[0] | y[1] | y[2] | y[3] | y[4]);
  assign d[6] = resetn &  w & y[5];
  assign d[7] = resetn &  w & y[6];
  assign d[8] = resetn &  w & (y[7] | y[8]);

  // 9 flip-flop
  genvar i;
  generate
    for (i = 0; i < 9; i++) begin : g_ff
      dff_r u_ff (.clk(clk), .d(d[i]), .q(y[i]));
    end
  endgenerate

  // Moore output
  assign z = y[4] | y[8];
endmodule
