`timescale 1ns/1ps
`include "check.svh"

// Only checks the 16-entry code table (active-low {g..a}). The expected table was written by hand and
// NOT cross-checked with the HEX figure in the DE10-Standard manual -> a consistency check, not a board test.
module tb_hex7seg;
  logic [3:0] d;
  logic [6:0] seg;
  int         errors = 0;
  string      n;
  logic [6:0] exp_tbl [16];

  hex7seg dut (.d(d), .seg(seg));

  initial begin
    exp_tbl[0]  = 7'h40; exp_tbl[1]  = 7'h79; exp_tbl[2]  = 7'h24; exp_tbl[3]  = 7'h30;
    exp_tbl[4]  = 7'h19; exp_tbl[5]  = 7'h12; exp_tbl[6]  = 7'h02; exp_tbl[7]  = 7'h78;
    exp_tbl[8]  = 7'h00; exp_tbl[9]  = 7'h10; exp_tbl[10] = 7'h08; exp_tbl[11] = 7'h03;
    exp_tbl[12] = 7'h46; exp_tbl[13] = 7'h21; exp_tbl[14] = 7'h06; exp_tbl[15] = 7'h0E;

    for (int i = 0; i < 16; i++) begin
      d = 4'(i);
      #1;
      n = $sformatf("T%02d_hex_%0X", i + 1, i);
      `CHECK(n, exp_tbl[i], seg)
    end

    `TB_DONE
  end
endmodule
