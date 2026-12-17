// fpu9_align_addsub — căn chỉnh định trị nhỏ (GUARD = 0) và cộng/trừ độ lớn 5 bit.
module fpu9_align_addsub (
  input  logic       sb,
  input  logic [4:0] mb,
  input  logic       ss,
  input  logic [4:0] ms,
  input  logic [3:0] exp_diff,
  output logic [5:0] sum
);
  logic [4:0] ms_aligned;

  assign ms_aligned = (exp_diff >= 4'd5) ? 5'd0 : (ms >> exp_diff);
  assign sum        = (sb == ss) ? ({1'b0, mb} + {1'b0, ms_aligned})
                                 : ({1'b0, mb} - {1'b0, ms_aligned});
endmodule
