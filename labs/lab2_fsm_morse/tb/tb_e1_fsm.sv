`timescale 1ns/1ps
`include "check.svh"

// Exp1, Table 1: one-hot, y0 = A ... y8 = I (A = 000000001). Kiểm fsm_onehot.
// Kịch bản và model: common/fsm9_tb_body.svh (dùng chung với tb_e1_fsm0, tb_e2_fsm_bin).
module tb_e1_fsm;
  localparam int YW = 9;
  function automatic logic [YW-1:0] code_of(input int s);
    return 9'd1 << s;
  endfunction
`define FSM_DUT fsm_onehot
`include "fsm9_tb_body.svh"
endmodule
