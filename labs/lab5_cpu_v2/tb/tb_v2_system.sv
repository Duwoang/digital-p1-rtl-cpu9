`timescale 1ns/1ps
`include "check.svh"

// Lab 5: checks top_sys = proc + ram128x9 + LED register + A8A7 decode, running mem/led_count.hex.
// Expected: LEDR shows 0, 1, 2, ... in turn (each change increments by exactly 1).
// Run changes OUT OF phase with the clock (asynchronously) so that sync2 matters. Regenerate led_count.hex
// (scripts/asm9.py) after changing the program; DELAY is small for fast simulation.
module tb_v2_system;
  parameter string INIT_FILE = "labs/lab5_cpu_v2/mem/led_count.hex";
  parameter int    N_STEPS   = 6;

  logic       Clock  = 1'b0;
  logic       Resetn = 1'b0;
  logic       Run    = 1'b0;
  logic [8:0] LEDR;
  int         errors = 0;

  top_sys #(.INIT_FILE(INIT_FILE)) dut (.Clock(Clock), .Resetn(Resetn), .Run(Run), .LEDR(LEDR));

  always #10 Clock = ~Clock;   // 50 MHz

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_v2_system);
  end
`endif

  initial begin
    #2000000;
    $fatal(1, "TIMEOUT");
  end

  logic [8:0] prev;
  int         c;

  initial begin
    #53 Resetn = 1'b1;          // release reset out of phase
    #37 Run    = 1'b1;          // asynchronous Run

    c = 0;                      // wait for the first LED write (LEDR = 0)
    while (LEDR !== 9'd0 && c < 2000) begin
      @(negedge Clock);
      c++;
    end
    `CHECK("SYS_first_led_is_0", 9'd0, LEDR)
    prev = LEDR;
    for (int k = 1; k <= N_STEPS; k++) begin
      c = 0;
      while (LEDR === prev && c < 2000) begin
        @(negedge Clock);
        c++;
      end
      `CHECK($sformatf("SYS_led_step%0d", k), 9'(k), LEDR)
      $display("INFO LEDR = %0d after %0d cycles", LEDR, c);
      prev = LEDR;
    end

    // White-box check that RAM boundary word 07F was written with 07F by led_count.asm;
    // if ram128x9 is later replaced by the IP Catalog RAM (altsyncram), this white-box line must be removed.
    `CHECK("SYS_ram_07F_boundary", 9'h07F, dut.u_ram.mem[7'h7F])

    // Run = 0: the CPU must stop (LEDR unchanged)
    Run = 1'b0;
    repeat (20) @(negedge Clock);    // sync2 + the instruction in flight completes
    prev = LEDR;
    repeat (500) @(negedge Clock);
    `CHECK("SYS_run0_holds_led", prev, LEDR)
    `TB_DONE
  end
endmodule
