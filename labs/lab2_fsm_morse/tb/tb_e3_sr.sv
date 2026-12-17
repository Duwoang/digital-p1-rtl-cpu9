`timescale 1ns/1ps
`include "check.svh"

// Exp3: checks seq_detect_sr (two 4-bit shift registers + combinational logic for z).
// Requirement: z must be IDENTICAL to the Exp1 FSM (same run-length model), including right after reset:
//   z = 1 when the last 4 bits (counted from reset) are equal. Right after reset z must be 0.
//   -> if both registers reset to 0000, z = 1 right after reset and T01 FAILs (README, OPEN 5).
// Besides z, also checks: after >= 4 pulses without reset, q1 and q0 both equal the last 4 bits of w
// (q[0] = newest bit, q[3] = oldest bit), regardless of the reset value you choose.
// Timing convention: change inputs right after a negedge, check at the next negedge.
module tb_e3_sr;
  logic       clk    = 1'b0;
  logic       resetn = 1'b0;
  logic       w      = 1'b0;
  logic [3:0] q1, q0;
  logic       z;
  int         errors = 0;

  seq_detect_sr dut (.clk(clk), .resetn(resetn), .w(w), .q1(q1), .q0(q0), .z(z));

  always #5 clk = ~clk;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_e3_sr);
  end
`endif

  initial begin
    #1000000;
    $fatal(1, "TIMEOUT");
  end

  // ---------------- reference model (same as Exp1) ----------------
  int         run   = 0;        // number of equal consecutive bits, saturating at 4
  logic       last  = 1'b0;
  int         valid = 0;        // number of consecutive pulses without reset (saturating at 4)
  logic [3:0] hist  = '0;       // last 4 bits of w, hist[0] = newest
  int         z_high = 0;

  task automatic model_update(input logic rn, input logic wi);
    if (!rn)              begin run = 0; last = 1'b0; valid = 0; end
    else begin
      if (run == 0)         begin run = 1; last = wi; end
      else if (wi === last) begin if (run < 4) run++; end
      else                  begin run = 1; last = wi; end
      hist = {hist[2:0], wi};
      if (valid < 4) valid++;
    end
  endtask

  task automatic step(input logic rn, input logic wi);
    resetn = rn;
    w      = wi;
    @(negedge clk);
    model_update(rn, wi);
    if (run == 4) z_high++;
    if (z !== (run == 4)) begin
      $display("FAIL model_mismatch_z exp z=%b got z=%b (q1=%b q0=%b) @%0t", (run == 4), z, q1, q0, $time);
      errors++;
    end
    if (valid == 4 && (q1 !== hist || q0 !== hist)) begin
      $display("FAIL model_mismatch_q exp q=%b got q1=%b q0=%b @%0t", hist, q1, q0, $time);
      errors++;
    end
  endtask

  task automatic chk(input string name, input logic ze);
    if (z !== ze) begin
      $display("FAIL %s exp z=%b got z=%b (q1=%b q0=%b) @%0t", name, ze, z, q1, q0, $time);
      errors++;
    end else begin
      $display("PASS %s", name);
    end
  endtask

  initial begin
    // T01: reset, z must be 0 (otherwise Exp3 cannot replace Exp1)
    resetn = 1'b0; w = 1'b0;
    repeat (2) @(negedge clk);
    model_update(1'b0, 1'b0);
    chk("T01_reset_z0", 1'b0);

    // T02: a single 0 right after reset is not 4 bits yet -> z = 0 (catches a "0s" register reset to 0000)
    step(1, 0); chk("T02a_one_zero_after_reset_z0", 1'b0);
    step(1, 0); chk("T02b_two_zeros_z0",            1'b0);
    step(1, 0); chk("T02c_three_zeros_z0",          1'b0);
    step(1, 0); chk("T02d_four_zeros_z1",           1'b1);
    step(1, 0); chk("T02e_five_zeros_overlap_z1",   1'b1);

    // T03: 5 bit 1
    step(1, 1); chk("T03a_one_z0",    1'b0);
    step(1, 1); step(1, 1);
    chk("T03b_three_z0",              1'b0);
    step(1, 1); chk("T03c_four_z1",   1'b1);
    step(1, 1); chk("T03d_five_z1",   1'b1);

    // T04: alternating bits never raise z
    step(1, 0); step(1, 1); step(1, 0); step(1, 1);
    chk("T04_alternating_z0", 1'b0);

    // T05: break the run at the 3rd bit
    step(1, 1); step(1, 1); step(1, 0); step(1, 1);
    chk("T05_broken_run_z0", 1'b0);

    // T06: synchronous reset while z = 1: unchanged before the posedge, 0 after the posedge
    step(1, 0); step(1, 0); step(1, 0); step(1, 0);
    chk("T06a_z1_before_reset", 1'b1);
    resetn = 1'b0; w = 1'b0; #1;
    chk("T06b_reset_is_synchronous", 1'b1);
    @(negedge clk);
    model_update(1'b0, 1'b0);
    chk("T06c_reset_z0", 1'b0);

    // T07: after reset, three 1s are not enough (catches a "1s" register reset to 1111)
    step(1, 1); step(1, 1); step(1, 1);
    chk("T07_three_ones_after_reset_z0", 1'b0);

    // T08: random, 75% keep the previous bit, ~1/64 of the cycles have a reset
    z_high = 0;
    for (int i = 0; i < 20000; i++) begin
      logic rn, wi;
      rn = ($urandom_range(0, 63) != 0);
      wi = ($urandom_range(0, 3) == 0) ? ~last : last;
      step(rn, wi);
    end
    $display("INFO random: 20000 chu ky, z=1 trong %0d chu ky", z_high);
    `CHECK("T08_random_z_asserted", 1'b1, (z_high > 0))

    `TB_DONE
  end
endmodule
