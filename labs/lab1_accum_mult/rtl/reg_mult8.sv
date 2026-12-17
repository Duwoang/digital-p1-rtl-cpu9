// reg_mult8: Lab 1 Exp 3: multiplier with input/output registers (Figure 2).
//   d : data input (SW7-0); ea/eb : enable for registers A / B (SW9 / SW8).
//   Reset: SYNCHRONOUS, active-low (KEY0), unlike Exp 1/2, as the handout specifies.
//   P = A_q * B_q is registered -> p_q updates one cycle AFTER a_q/b_q (latency 2 from loading).
// LEDR selection (show A or B) and HEX3-0 are board wiring -> not part of this module.
module reg_mult8 (
  input  logic        clk,
  input  logic        rst_n,
  input  logic [7:0]  d,
  input  logic        ea,
  input  logic        eb,
  output logic [7:0]  a_q,
  output logic [7:0]  b_q,
  output logic [15:0] p_q
);
  logic [15:0] prod;

  mult8 u_mult (.a(a_q), .b(b_q), .p(prod));

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      a_q <= 8'h00;
      b_q <= 8'h00;
      p_q <= 16'h0000;
    end else begin
      if (ea) a_q <= d;
      if (eb) b_q <= d;
      p_q <= prod;
    end
  end
endmodule
