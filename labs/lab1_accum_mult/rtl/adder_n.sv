// adder_n — ripple-carry adder N bit từ N full adder.
// ovf (signed 2's complement) = carry vào MSB XOR carry ra khỏi MSB (cách "so sánh carry" trong Lab 1).
// Phép trừ A-B: nối b = ~B và cin = 1. Khi đó cout = 1 nghĩa là KHÔNG mượn (A >= B, unsigned).
//
// Lint: Verilator coi vector carry `c` là một biến duy nhất nên báo UNOPTFLAT giả (không có vòng thật)
// -> dùng split_var. Khi dùng trong mult8, hàng đầu có phần cao luôn bằng 0 nên báo UNUSEDSIGNAL/UNDRIVEN
// (không ảnh hưởng chức năng) -> tắt hai cảnh báo này cho riêng module này.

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
