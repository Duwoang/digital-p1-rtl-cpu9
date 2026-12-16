// Lab 3: 8-bit floating-point adder/subtractor (combinational).
// Format: [7]=S, [6:4]=E (bias 3), [3:0]=F; value = (-1)^S * 1.F * 2^(E-3).
// Policy: GUARD=0 (truncate on align), truncate on normalize, UF_FLUSH=1 (underflow -> zero), ZERO_CODE=8'h00.
module fpu8_addsub (
  input  logic [7:0] a,
  input  logic [7:0] b,
  input  logic       s,        // 0 = a + b, 1 = a - b
  output logic [7:0] result,
  output logic       z,        // 1 when result is zero
  output logic       ov        // 1 when overflow (e_calc > 6)
);
  logic              sb, ss;
  logic [2:0]        eb, exp_diff;
  logic [4:0]        mb, ms;
  logic [5:0]        sum;
  logic signed [4:0] e_calc;
  logic [3:0]        norm_f;
  logic              is_zero;

  fpu8_compare u_cmp (
    .a(a), .b(b), .s(s),
    .sb(sb), .eb(eb), .mb(mb),
    .ss(ss), .ms(ms), .exp_diff(exp_diff)
  );

  fpu8_align_addsub u_alu (
    .sb(sb), .mb(mb),
    .ss(ss), .ms(ms),
    .exp_diff(exp_diff),
    .sum(sum)
  );

  fpu8_normalize u_norm (
    .eb(eb), .sum(sum),
    .e_calc(e_calc), .norm_f(norm_f), .is_zero(is_zero)
  );

  always_comb begin
    if (is_zero || (e_calc < 5'sd0)) begin
      z      = 1'b1;
      ov     = 1'b0;
      result = 8'h00;
    end else if (e_calc > 5'sd6) begin
      z      = 1'b0;
      ov     = 1'b1;
      result = 8'h00;
    end else begin
      z      = 1'b0;
      ov     = 1'b0;
      result = {sb, e_calc[2:0], norm_f};
    end
  end
endmodule
