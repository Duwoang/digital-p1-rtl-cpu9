// Exp3 / Pre-Lab Ex3: thanh ghi dịch 4 bit (Figure 3): din -> L1 -> L2 -> L3 -> L4.
// q[0] = L1 (bit mới nhất), q[3] = L4 (bit cũ nhất).
// Reset: xem README (ASSUMPTION: đồng bộ, tích cực thấp, theo Exp1). Hình vẽ chân clear tích cực thấp.
module shift_reg4 (
  input  logic       clk,
  input  logic       resetn,
  input  logic       din,
  output logic [3:0] q
);
  always_ff @(posedge clk) begin
    if (!resetn) q <= 4'b0000;   // TODO: giá trị reset có đúng cho cả thanh ghi "0s" không? (README, OPEN)
    else         q <= q;         // TODO: dịch din vào L1, L1->L2, L2->L3, L3->L4
  end
endmodule
