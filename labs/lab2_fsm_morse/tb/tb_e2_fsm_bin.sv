`timescale 1ns/1ps
`include "check.svh"

// Exp2: mã nhị phân 4 bit theo Table 3 của Lab (A = 0000 ... H = 0111, I = 1000). Kiểm fsm_binary.
// Kịch bản và model: common/fsm9_tb_body.svh (dùng chung với tb_e1_fsm, tb_e1_fsm0).
module tb_e2_fsm_bin;
  localparam int YW = 4;
  function automatic logic [YW-1:0] code_of(input int s);
    return 4'(s);
  endfunction
`define FSM_DUT fsm_binary
`include "fsm9_tb_body.svh"
endmodule
