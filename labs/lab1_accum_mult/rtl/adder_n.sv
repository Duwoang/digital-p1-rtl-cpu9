// adder_n: N-bit ripple-carry adder built from N full adders.
// ovf (signed two's complement) = carry into the MSB XOR carry out of the MSB (the "carry comparison" method of Lab 1).
// Subtraction A-B: connect b = ~B and cin = 1. Then cout = 1 means NO borrow (A >= B, unsigned).
//
// Lint: Verilator treats the carry vector `c` as a single variable and reports a false UNOPTFLAT (no real loop)
// -> split_var is used. Inside mult8 the first row's upper part is always 0, which triggers UNUSEDSIGNAL/UNDRIVEN
// (no functional effect) -> these two warnings are disabled for this module only.

// verilator lint_off UNUSEDSIGNAL
// verilator lint_off UNDRIVEN
module adder_n #(
  parameter int N = 8
) (
  input  logic [N-1:0] a,
  input  logic [N-1:0] b,
  input  logic         cin,
  output logic [N-1:0] sum,
  output logic         cout,
  output logic         ovf
);
  logic [N:0] c /*verilator split_var*/;
  assign c[0] = cin;

  genvar i;
  generate
    for (i = 0; i < N; i++) begin : g_fa
      fa u_fa (.a(a[i]), .b(b[i]), .cin(c[i]), .s(sum[i]), .cout(c[i+1]));
    end
  endgenerate

  assign cout = c[N];
  assign ovf  = c[N] ^ c[N-1];
endmodule
// verilator lint_on UNDRIVEN
// verilator lint_on UNUSEDSIGNAL
