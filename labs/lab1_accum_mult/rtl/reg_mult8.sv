// reg_mult8 — Lab 1 Exp 3: multiplier có thanh ghi vào/ra (Figure 2).
//   d : dữ liệu vào (SW7-0); ea/eb : enable thanh ghi A / B (SW9 / SW8).
//   Reset: ĐỒNG BỘ, tích cực thấp (KEY0) — khác Exp 1/2, theo đúng đề.
//   P = A_q * B_q được đăng ký -> p_q cập nhật SAU a_q/b_q một chu kỳ (latency 2 kể từ lúc nạp).
// Phần chọn LEDR (hiện A hay B) và HEX3-0 là ghép chân board -> không thuộc module này.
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
