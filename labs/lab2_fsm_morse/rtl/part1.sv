// Lớp bọc theo đề Lab 2 Exp1 (ghép chân DE10-Standard): SW0 = resetn, SW1 = w, KEY0 = clk bấm tay,
// LEDR8..LEDR0 = y8..y0, LEDR9 = z. Chỉ để ghép chân; mô phỏng dùng thẳng fsm_onehot.
// Lưu ý: KEY của DE10 tích cực thấp (nhả nút -> cạnh lên). Chưa chạy trên board (không có kit).
/* verilator lint_off UNUSEDSIGNAL */
module part1 (
  input  logic [9:0] SW,
  input  logic [3:0] KEY,
  output logic [9:0] LEDR
);
/* verilator lint_on UNUSEDSIGNAL */
  logic [8:0] y;
  logic       z;

  fsm_onehot u_fsm (.clk(KEY[0]), .resetn(SW[0]), .w(SW[1]), .y(y), .z(z));

  assign LEDR[8:0] = y;
  assign LEDR[9]   = z;
endmodule
