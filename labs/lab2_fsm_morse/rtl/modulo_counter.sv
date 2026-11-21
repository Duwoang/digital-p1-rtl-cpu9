// Pre-Lab Ex4: tạo xung enable 1 chu kỳ clk, lặp lại mỗi MAX chu kỳ.
// Thời gian thật khai báo bằng tham số: CLOCK_50 = 50 MHz -> 1 s = 50_000_000 chu kỳ. Sim đặt MAX nhỏ (vd 8).
module modulo_counter #(
  parameter int MAX = 50_000_000
) (
  input  logic clk,
  input  logic resetn,   // đồng bộ, tích cực thấp
  output logic tick      // =1 đúng 1 chu kỳ clk mỗi MAX chu kỳ
);
  logic [$clog2(MAX)-1:0] cnt;

  // TODO: đếm 0..MAX-1, reset về 0, tick khi đếm tới MAX-1
  always_ff @(posedge clk) begin
    if (!resetn) cnt <= '0;
    else         cnt <= cnt;
  end

  assign tick = 1'b0;   // TODO
endmodule
