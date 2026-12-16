// Align smaller mantissa (GUARD = 0: shifted-out bits are truncated) and add/subtract magnitudes.
module fpu8_align_addsub (
  input  logic       sb,
  input  logic [4:0] mb,
  input  logic       ss,
  input  logic [4:0] ms,
  input  logic [2:0] exp_diff,
  output logic [5:0] sum
);
  logic [4:0] ms_aligned;

  assign ms_aligned = ms >> exp_diff;
  assign sum        = (sb == ss) ? ({1'b0, mb} + {1'b0, ms_aligned})
                                 : ({1'b0, mb} - {1'b0, ms_aligned});
endmodule
