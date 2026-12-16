// Pre-Lab Ex4: tao xung enable 1 chu ky clk, lap lai moi MAX chu ky.
// Ho tro reset bat dong bo tich cuc thap de dung duoc trong Exp4 (KEY0 async reset).
module modulo_counter #(
  parameter int MAX = 50_000_000
) (
  input  logic clk,
  input  logic resetn,
  output logic tick
);
  localparam int W = (MAX > 1) ? $clog2(MAX) : 1;
  logic [W-1:0] cnt;

  always_ff @(posedge clk or negedge resetn) begin
    if (!resetn)               cnt <= '0;
    else if (cnt == W'(MAX-1)) cnt <= '0;
    else                       cnt <= cnt + W'(1);
  end

  assign tick = (cnt == W'(MAX - 1));
endmodule
