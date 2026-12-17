// accum8: Lab 1 Exp 1 + Exp 2: 8-bit accumulator, S <= S +/- A on every rising clk edge.
// add_sub = 0: S + A ; add_sub = 1: S - A  (Exp 1 = add_sub tied to 0).
// Reset: asynchronous, active-low (per the handout: KEY0).
// Registers: a_q (registered A, for display), s_q, c_q (carry), v_q (signed overflow).
// ASSUMPTION: the adder takes A directly from the input; a_q is only a registered copy for display on HEX3-2.
// For subtraction: c_q = 1 means no borrow (A <= S); v_q is computed with b = ~A, cin = 1.
module accum8 (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [7:0] a,
  input  logic       add_sub,
  output logic [7:0] a_q,
  output logic [7:0] s_q,
  output logic       c_q,
  output logic       v_q
);
  logic [7:0] b_eff;
  logic [7:0] sum;
  logic       cout, ovf;

  assign b_eff = a ^ {8{add_sub}};

  adder_n #(.N(8)) u_add (
    .a(s_q), .b(b_eff), .cin(add_sub), .sum(sum), .cout(cout), .ovf(ovf)
  );

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      a_q <= 8'h00;
      s_q <= 8'h00;
      c_q <= 1'b0;
      v_q <= 1'b0;
    end else begin
      a_q <= a;
      s_q <= sum;
      c_q <= cout;
      v_q <= ovf;
    end
  end
endmodule
