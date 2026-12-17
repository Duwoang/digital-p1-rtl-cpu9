`timescale 1ns/1ps
`include "check.svh"

// Lab 6: checks top_sys (copied from Lab 5) with proc V3, running mem/addf_demo.hex:
// R0 = 1.0; each loop R0 <- R0 +f 0.75, then output to LEDR.
// Expected (hand-calculated): 1.75 = 07C, 2.5 = 084, 3.25 = 08A, 4.0 = 090, 4.75 = 093, 5.5 = 096.
module tb_v3_system;
  parameter string INIT_FILE = "labs/lab6_cpu_v3/mem/addf_demo.hex";

  logic       Clock  = 1'b0;
  logic       Resetn = 1'b0;
  logic       Run    = 1'b0;
  logic [8:0] LEDR;
  int         errors = 0;

  top_sys #(.INIT_FILE(INIT_FILE)) dut (.Clock(Clock), .Resetn(Resetn), .Run(Run), .LEDR(LEDR));

  always #10 Clock = ~Clock;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_v3_system);
  end
`endif

  initial begin
    #2000000;
    $fatal(1, "TIMEOUT");
  end

  logic [8:0] exp [6] = '{9'h07C, 9'h084, 9'h08A, 9'h090, 9'h093, 9'h096};
  logic [8:0] prev;
  int         c;

  initial begin
    #53 Resetn = 1'b1;
    #37 Run    = 1'b1;
    prev = LEDR;
    foreach (exp[k]) begin
      c = 0;
      while (LEDR === prev && c < 3000) begin
        @(negedge Clock);
        c++;
      end
      `CHECK($sformatf("SYS3_led_%0d", k), exp[k], LEDR)
      prev = LEDR;
    end
    `TB_DONE
  end
endmodule
