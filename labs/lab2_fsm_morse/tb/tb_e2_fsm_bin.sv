`timescale 1ns/1ps
`include "check.svh"

// Exp2: 4-bit binary code per Table 3 of the lab (A = 0000 ... H = 0111, I = 1000). Checks fsm_binary.
// Scenario and model: common/fsm9_tb_body.svh (shared with tb_e1_fsm, tb_e1_fsm0).
module tb_e2_fsm_bin;
  localparam int YW = 4;
  function automatic logic [YW-1:0] code_of(input int s);
    return 4'(s);
  endfunction
`define FSM_DUT fsm_binary
`include "fsm9_tb_body.svh"
endmodule
