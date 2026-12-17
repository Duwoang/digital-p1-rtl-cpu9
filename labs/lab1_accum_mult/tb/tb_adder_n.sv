`timescale 1ns/1ps
`include "check.svh"

// Checks adder_n with N=4 and N=8: EXHAUSTIVE sweep of every (a, b, cin) against an independent model
// (sum with the + operator, overflow by comparing signs, unlike the carry comparison used by the DUT).
module tb_adder_n;
  int errors = 0;

  logic [3:0] a4, b4, s4;  logic ci4, co4, ov4;
  logic [7:0] a8, b8, s8;  logic ci8, co8, ov8;

  adder_n #(.N(4)) d4 (.a(a4), .b(b4), .cin(ci4), .sum(s4), .cout(co4), .ovf(ov4));
  adder_n #(.N(8)) d8 (.a(a8), .b(b8), .cin(ci8), .sum(s8), .cout(co8), .ovf(ov8));

  initial begin
    #20000000;
    $fatal(1, "TIMEOUT");
  end

  int bad4, bad8;
  logic [4:0] t4;
  logic [8:0] t8;
  logic       e_ov4, e_ov8;

  initial begin
    bad4 = 0; bad8 = 0;

    // Exhaustive 4-bit: 16*16*2 = 512 combinations
    for (int x = 0; x < 16; x++)
      for (int y = 0; y < 16; y++)
        for (int c = 0; c < 2; c++) begin
          a4 = x[3:0]; b4 = y[3:0]; ci4 = c[0];
          #1;
          t4    = {1'b0, a4} + {1'b0, b4} + {4'b0, ci4};
          e_ov4 = (a4[3] == b4[3]) && (t4[3] != a4[3]);
          if (s4 !== t4[3:0] || co4 !== t4[4] || ov4 !== e_ov4) begin
            bad4++;
            $display("FAIL adder4 a=%0h b=%0h cin=%0d got s=%0h c=%0b v=%0b exp s=%0h c=%0b v=%0b",
                     a4, b4, ci4, s4, co4, ov4, t4[3:0], t4[4], e_ov4);
          end
        end
    `CHECK("T01_adder4_exhaustive_mismatch", 0, bad4)

    // Exhaustive 8-bit: 256*256*2 = 131072 combinations
    for (int x = 0; x < 256; x++)
      for (int y = 0; y < 256; y++)
        for (int c = 0; c < 2; c++) begin
          a8 = x[7:0]; b8 = y[7:0]; ci8 = c[0];
          #1;
          t8    = {1'b0, a8} + {1'b0, b8} + {8'b0, ci8};
          e_ov8 = (a8[7] == b8[7]) && (t8[7] != a8[7]);
          if (s8 !== t8[7:0] || co8 !== t8[8] || ov8 !== e_ov8) begin
            bad8++;
            if (bad8 <= 5)
              $display("FAIL adder8 a=%0h b=%0h cin=%0d got s=%0h c=%0b v=%0b exp s=%0h c=%0b v=%0b",
                       a8, b8, ci8, s8, co8, ov8, t8[7:0], t8[8], e_ov8);
          end
        end
    `CHECK("T02_adder8_exhaustive_mismatch", 0, bad8)

    // Specific overflow cases (examples from the report)
    a8 = 8'h7F; b8 = 8'h01; ci8 = 1'b0; #1;
    `CHECK("T03_7F_plus_01_sum80", 8'h80, s8)
    `CHECK("T03_7F_plus_01_ovf1",  1'b1,  ov8)
    `CHECK("T03_7F_plus_01_carry0",1'b0,  co8)
    a8 = 8'h80; b8 = 8'h80; ci8 = 1'b0; #1;
    `CHECK("T04_80_plus_80_sum00", 8'h00, s8)
    `CHECK("T04_80_plus_80_ovf1",  1'b1,  ov8)
    `CHECK("T04_80_plus_80_carry1",1'b1,  co8)

    `TB_DONE
  end
endmodule
