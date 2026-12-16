// Normalize 6-bit mantissa sum and adjust exponent (5-bit signed to detect overflow/underflow).
module fpu8_normalize (
  input  logic        [2:0] eb,
  input  logic        [5:0] sum,
  output logic signed [4:0] e_calc,
  output logic        [3:0] norm_f,
  output logic              is_zero
);
  logic [2:0] lz;

  always_comb begin
    is_zero = (sum == 6'd0);
    lz      = 3'd0;
    norm_f  = 4'd0;
    e_calc  = 5'sd0;

    if (!is_zero) begin
      if (sum[5]) begin
        norm_f = sum[4:1];
        e_calc = $signed({2'b00, eb}) + 5'sd1;
      end else begin
        if      (sum[4]) lz = 3'd0;
        else if (sum[3]) lz = 3'd1;
        else if (sum[2]) lz = 3'd2;
        else if (sum[1]) lz = 3'd3;
        else             lz = 3'd4;

        norm_f  = 4'(sum[4:0] << lz);
        e_calc  = $signed({2'b00, eb}) - $signed({2'b00, lz});
      end
    end
  end
endmodule
