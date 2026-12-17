// fpu9_addsub: 9-bit add/subtract FPU for Lab 6: [8]=S, [7:4]=E (bias 7), [3:0]=F.
// Policy: GUARD=0, truncate, UF_FLUSH=1 (underflow -> 9'h000, z=1), E_MAX=14 (ov when E > 14).
module fpu9_addsub (
  input  logic [8:0] a,
  input  logic [8:0] b,
  input  logic       s,
  output logic [8:0] result,
  output logic       z,
  output logic       ov
);
  logic              sb, ss;
  logic [3:0]        eb, exp_diff, norm_f;
  logic [4:0]        mb, ms;
  logic [5:0]        sum;
  logic signed [5:0] e_calc;
  logic              is_zero;

  fpu9_compare u_cmp (
    .a(a), .b(b), .s(s),
    .sb(sb), .eb(eb), .mb(mb),
    .ss(ss), .ms(ms), .exp_diff(exp_diff)
  );

  fpu9_align_addsub u_alu (
    .sb(sb), .mb(mb),
    .ss(ss), .ms(ms),
    .exp_diff(exp_diff),
    .sum(sum)
  );

  fpu9_normalize u_norm (
    .eb(eb), .sum(sum),
    .e_calc(e_calc), .norm_f(norm_f), .is_zero(is_zero)
  );

  always_comb begin
    if (is_zero || (e_calc < 6'sd0)) begin
      z      = 1'b1;
      ov     = 1'b0;
      result = 9'h000;
    end else if (e_calc > 6'sd14) begin
      z      = 1'b0;
      ov     = 1'b1;
      result = 9'h000;
    end else begin
      z      = 1'b0;
      ov     = 1'b0;
      result = {sb, e_calc[3:0], norm_f};
    end
  end
endmodule
