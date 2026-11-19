// counter4 — module nhỏ nhất để kiểm tra toolchain (G0). Không thuộc Lab nào.
module counter4 (
  input  logic       clk,
  input  logic       rst_n,   // reset đồng bộ, tích cực thấp
  input  logic       en,
  output logic [3:0] q
);
  always_ff @(posedge clk) begin
    if (!rst_n)  q <= 4'd0;
    else if (en) q <= q + 4'd1;
  end
endmodule
