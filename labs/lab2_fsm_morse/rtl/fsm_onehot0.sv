// Exp1 step 5, Table 2: modified one-hot, reset to ALL ZEROS (A = 000000000).
// y0 = 1 in every state other than A ("has left A"), so A is detected as ~y0.
// Compared with Table 1, only 3 equations change: y0+, y1+, y5+ (see docs/equations.md).

module fsm_onehot0 (
  input  logic       clk,
  input  logic       resetn,   // SYNCHRONOUS active-low reset (SW0 on the board)
  input  logic       w,        // data input (SW1)
  output logic [8:0] y,        // current state, Table 2 encoding
  output logic       z         // LEDR9
);
  logic [8:0] d;               // D input of each flip-flop = next state

  assign d[0] = resetn;                                              // every next state (except reset) has y0 = 1
  assign d[1] = resetn & ~w & (~y[0] | y[5] | y[6] | y[7] | y[8]);   
  assign d[2] = resetn & ~w & y[1];                                  
  assign d[3] = resetn & ~w & y[2];                                  
  assign d[4] = resetn & ~w & (y[3] | y[4]);                         
  assign d[5] = resetn &  w & (~y[0] | y[1] | y[2] | y[3] | y[4]);   
  assign d[6] = resetn &  w & y[5];                                  
  assign d[7] = resetn &  w & y[6];                                  
  assign d[8] = resetn &  w & (y[7] | y[8]);                        

  genvar i;
  generate
    for (i = 0; i < 9; i++) begin : g_ff
      dff_r u_ff (.clk(clk), .d(d[i]), .q(y[i]));
    end
  endgenerate

  assign z = y[4] | y[8];      
endmodule
