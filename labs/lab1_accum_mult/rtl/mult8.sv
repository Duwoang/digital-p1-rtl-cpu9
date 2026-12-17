// mult8: 8x8 -> 16-bit array multiplier: 8 partial products (A AND b[i]) << i accumulated with adder_n.
// Purely combinational (no clock). Pre-Lab 1 Ex. 2 / Lab 1 Exp 3.
module mult8 (
  input  logic [7:0]  a,
  input  logic [7:0]  b,
  output logic [15:0] p
);
  logic [15:0] pp  [8];
  logic [15:0] acc [8] /*verilator split_var*/;

  genvar i;
  generate
    for (i = 0; i < 8; i++) begin : g_pp
      assign pp[i] = 16'({8'h00, (a & {8{b[i]}})} << i);
    end

    assign acc[0] = pp[0];

    for (i = 1; i < 8; i++) begin : g_row
      // verilator lint_off UNUSEDSIGNAL
      logic co, ov;
      // verilator lint_on UNUSEDSIGNAL
      adder_n #(.N(16)) u_row (
        .a(acc[i-1]), .b(pp[i]), .cin(1'b0), .sum(acc[i]), .cout(co), .ovf(ov)
      );
    end
  endgenerate

  assign p = acc[7];
endmodule
