// alu8: Lab 1 Exp 4: ALU with input/output registers. Sel: 000 add, 001 sub, 010 mul (Table 1).
// Inputs a, b are 8-bit unsigned; result y_q is 16 bits.
// ASSUMPTION (the handout does not specify the result format):
//   add: {7'b0, carry, sum8}            (0..510)
//   sub: (a - b) mod 2^16, i.e. the 16-bit two's complement of a-b (a<b -> upper byte = FF)
//   mul: a*b 16 bit
//   other sel (011..111): y = 0
// Synchronous active-low reset (not specified for Exp 4; same choice as Exp 3). Latency: 2 cycles.
module alu8 (
  input  logic        clk,
  input  logic        rst_n,
  input  logic [7:0]  a,
  input  logic [7:0]  b,
  input  logic [2:0]  sel,
  output logic [15:0] y_q
);
  logic [7:0]  a_q, b_q;
  logic [2:0]  sel_q;
  logic [7:0]  add_s, sub_s;
  logic        add_c, sub_c;
  logic [15:0] mul_p;
  logic [15:0] y_d;
  // verilator lint_off UNUSEDSIGNAL
  logic        add_v, sub_v;
  // verilator lint_on UNUSEDSIGNAL

  adder_n #(.N(8)) u_add (.a(a_q), .b(b_q),  .cin(1'b0), .sum(add_s), .cout(add_c), .ovf(add_v));
  adder_n #(.N(8)) u_sub (.a(a_q), .b(~b_q), .cin(1'b1), .sum(sub_s), .cout(sub_c), .ovf(sub_v));
  mult8            u_mul (.a(a_q), .b(b_q),  .p(mul_p));

  always_comb begin
    unique case (sel_q)
      3'b000:  y_d = {7'b0, add_c, add_s};
      3'b001:  y_d = sub_c ? {8'h00, sub_s} : {8'hFF, sub_s};
      3'b010:  y_d = mul_p;
      default: y_d = 16'h0000;
    endcase
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      a_q   <= 8'h00;
      b_q   <= 8'h00;
      sel_q <= 3'b000;
      y_q   <= 16'h0000;
    end else begin
      a_q   <= a;
      b_q   <= b;
      sel_q <= sel;
      y_q   <= y_d;
    end
  end
endmodule
