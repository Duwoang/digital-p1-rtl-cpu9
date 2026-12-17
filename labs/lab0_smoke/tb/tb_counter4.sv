`timescale 1ns/1ps
`include "check.svh"

// Timing convention: change inputs at negedge, check outputs at negedge (after the posedge) -> no races.
module tb_counter4;
  logic       clk = 1'b0;
  logic       rst_n = 1'b0;
  logic       en = 1'b0;
  logic [3:0] q;
  int         errors = 0;

  counter4 dut (.clk(clk), .rst_n(rst_n), .en(en), .q(q));

  always #5 clk = ~clk;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_counter4);
  end
`endif

  // Watchdog: report an error if the TB hangs instead of running forever.
  initial begin
    #20000;
    $fatal(1, "TIMEOUT");
  end

  initial begin
    // T01: reset -> q = 0
    repeat (2) @(posedge clk);
    @(negedge clk);
    `CHECK("T01_reset_q0", 4'd0, q);

    // T02: en=1, count 3 pulses -> 3
    rst_n = 1'b1; en = 1'b1;
    repeat (3) @(posedge clk);
    @(negedge clk);
    `CHECK("T02_count_3", 4'd3, q);

    // T03: en=0 -> hold
    en = 1'b0;
    repeat (2) @(posedge clk);
    @(negedge clk);
    `CHECK("T03_hold_3", 4'd3, q);

    // T04: boundary: 3 + 13 = 16 -> wraps to 0
    en = 1'b1;
    repeat (13) @(posedge clk);
    @(negedge clk);
    `CHECK("T04_rollover_0", 4'd0, q);

    // T05: reset midway
    repeat (5) @(posedge clk);
    @(negedge clk);
    `CHECK("T05a_count_5", 4'd5, q);
    rst_n = 1'b0;
    @(posedge clk);
    @(negedge clk);
    `CHECK("T05b_reset_mid_count", 4'd0, q);

    `TB_DONE
  end
endmodule
