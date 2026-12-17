// fpu9_compare: field extraction and magnitude compare {E, M} for the 9-bit FPU ([8]=S, [7:4]=E, [3:0]=F).
module fpu9_compare (
  input  logic [8:0] a,
  input  logic [8:0] b,
  input  logic       s,        // 0 = a + b, 1 = a - b
  output logic       sb,
  output logic [3:0] eb,
  output logic [4:0] mb,
  output logic       ss,
  output logic [4:0] ms,
  output logic [3:0] exp_diff
);
  logic       sa, sb_eff;
  logic [3:0] ea, eb_in;
  logic [4:0] ma, mb_in;
  logic       a_ge_b;

  assign sa     = a[8];
  assign ea     = a[7:4];
  assign ma     = {1'b1, a[3:0]};

  assign sb_eff = b[8] ^ s;
  assign eb_in  = b[7:4];
  assign mb_in  = {1'b1, b[3:0]};

  assign a_ge_b = ({ea, ma} >= {eb_in, mb_in});

  always_comb begin
    if (a_ge_b) begin
      sb       = sa;
      eb       = ea;
      mb       = ma;
      ss       = sb_eff;
      ms       = mb_in;
      exp_diff = ea - eb_in;
    end else begin
      sb       = sb_eff;
      eb       = eb_in;
      mb       = mb_in;
      ss       = sa;
      ms       = ma;
      exp_diff = eb_in - ea;
    end
  end
endmodule
