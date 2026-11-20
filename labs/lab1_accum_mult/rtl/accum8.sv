// accum8 — Lab 1 Exp 1 + Exp 2: accumulator 8 bit, S <= S +/- A mỗi cạnh lên clk.
// add_sub = 0: S + A ; add_sub = 1: S - A  (Exp 1 = nối add_sub = 0).
// Reset: bất đồng bộ, tích cực thấp (theo đề: KEY0).
// Thanh ghi: a_q (A đã đăng ký, để hiển thị), s_q, c_q (carry), v_q (overflow signed).
// ASSUMPTION: adder dùng A trực tiếp từ input, a_q chỉ là bản đăng ký để hiển thị HEX3-2.
// Với phép trừ: c_q = 1 nghĩa là không mượn (A <= S), v_q tính trên b = ~A, cin = 1.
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
