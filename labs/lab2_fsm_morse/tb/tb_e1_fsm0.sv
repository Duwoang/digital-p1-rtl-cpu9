`timescale 1ns/1ps
`include "check.svh"

// Exp1 bước 5, Table 2: one-hot sửa đổi, A = 000000000, y0 = 1 ở mọi trạng thái khác A. Kiểm fsm_onehot0.
// Kịch bản và model: common/fsm9_tb_body.svh (dùng chung với tb_e1_fsm, tb_e2_fsm_bin).
module tb_e1_fsm0;
  localparam int YW = 9;
  function automatic logic [YW-1:0] code_of(input int s);
    return (s == 0) ? 9'd0 : ((9'd1 << s) | 9'd1);
  endfunction
`define FSM_DUT fsm_onehot0
`include "fsm9_tb_body.svh"
endmodule
