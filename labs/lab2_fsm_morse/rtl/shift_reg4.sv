// Exp3 / Pre-Lab Ex3: thanh ghi dich 4 bit (din -> L1 -> L2 -> L3 -> L4).
// q[0] = L1 (bit moi nhat), q[3] = L4 (bit cu nhat).
// Reset dong bo, tich cuc thap, gia tri reset tham so hoa (0000 cho "1s", 1111 cho "0s").
module shift_reg4 #(
  parameter logic [3:0] RST_VAL = 4'b0000
) (
  input  logic       clk,
  input  logic       resetn,
  input  logic       din,
  output logic [3:0] q
);
  always_ff @(posedge clk) begin
    if (!resetn) q <= RST_VAL;
    else         q <= {q[2:0], din};
  end
endmodule
