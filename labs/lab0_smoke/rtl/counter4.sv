// counter4: smallest module, used to check the toolchain (G0). Not part of any lab.
module counter4 (
  input  logic       clk,
  input  logic       rst_n,   // synchronous active-low reset
  input  logic       en,
  output logic [3:0] q
);
  always_ff @(posedge clk) begin
    if (!rst_n)  q <= 4'd0;
    else if (en) q <= q + 4'd1;
  end
endmodule
