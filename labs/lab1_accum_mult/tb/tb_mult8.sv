`timescale 1ns/1ps
`include "check.svh"

// mult8 (combinational): EXHAUSTIVE sweep of 256*256 = 65536 pairs against the SystemVerilog * operator (allowed in the TB).
module tb_mult8;
  logic [7:0]  a, b;
  logic [15:0] p;
  int          errors = 0;
  int          bad;
  logic [15:0] e;

  mult8 dut (.a(a), .b(b), .p(p));

  initial begin
    #2000000;
    $fatal(1, "TIMEOUT");
  end

  initial begin
    bad = 0;
    for (int x = 0; x < 256; x++)
      for (int y = 0; y < 256; y++) begin
        a = x[7:0]; b = y[7:0];
        #1;
        e = 16'(x * y);
        if (p !== e) begin
          bad++;
          if (bad <= 5) $display("FAIL mult a=%0d b=%0d got=%0h exp=%0h", a, b, p, e);
        end
      end
    `CHECK("T01_mult8_exhaustive_mismatch", 0, bad)

    a = 8'd12; b = 8'd11; #1;
    `CHECK("T02_12x11_132", 16'd132, p)
    a = 8'hFF; b = 8'hFF; #1;
    `CHECK("T03_FFxFF", 16'hFE01, p)
    a = 8'hFF; b = 8'h00; #1;
    `CHECK("T04_FFx0", 16'h0000, p)

    `TB_DONE
  end
endmodule
