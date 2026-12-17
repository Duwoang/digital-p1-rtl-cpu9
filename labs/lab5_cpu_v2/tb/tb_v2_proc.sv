`timescale 1ns/1ps
`include "check.svh"
`include "cpu9_isa.svh"

// Lab 5: checks proc V2 (fetch from memory, PC = R7, ld/st/mvnz) as a BLACK BOX through DIN/ADDR/DOUT/W.
// Includes: V2-T01..T09 (run_v2_suite), ISS comparison of all 512 words + cycle count,
// boundary addresses (000, 1FE), opcode 111 = NOP, and a cross-run of the Lab 4 prog_e2.hex.
module tb_v2_proc;
  import cpu9_isa::*;
  int errors = 0;

`include "cpu9_tb_harness.svh"

  proc dut (.DIN(DIN), .Resetn(Resetn), .Clock(Clock), .Run(Run), .DOUT(DOUT), .ADDR(ADDR), .W(W));

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_v2_proc);
  end
`endif

  initial begin
    #2000000;
    $fatal(1, "TIMEOUT");
  end

  // Cross-run of prog_e2.hex (Lab 4): patch mvi R7,#0x0FF (words 10..11) into NOPs because R7 is the PC in V2,
  // append st R0..R6 to addresses 120..126 + HALT, then compare everything with the ISS.
  task automatic prog_cross_v1();
    asm_clear();
    $readmemh("labs/lab4_cpu_v1/mem/prog_e2.hex", mem, 0, 25);
    `CHECK("V2_cross_patch_is_mvi_R7", enc(OP_MVI, 7, 0), mem[10])
    mem[10] = enc(OP_MV, 0, 0);
    mem[11] = enc(OP_MV, 0, 0);
    ap = 26;
    MVI(6, 9'h120); I(OP_ST, 0, 6);
    MVI(6, 9'h121); I(OP_ST, 1, 6);
    MVI(6, 9'h122); I(OP_ST, 2, 6);
    MVI(6, 9'h123); I(OP_ST, 3, 6);
    MVI(6, 9'h124); I(OP_ST, 4, 6);
    MVI(6, 9'h125); I(OP_ST, 5, 6);
    HALT(6);
    run_prog("V2_cross_v1", 9'h120, 9'h125);
    expect_mem("V2_cross_R0", 9'h120, 9'd3);
    expect_mem("V2_cross_R1", 9'h121, 9'd100);
    expect_mem("V2_cross_R2", 9'h122, 9'd8);
    expect_mem("V2_cross_R4", 9'h124, 9'h1FA);
    expect_mem("V2_cross_R5", 9'h125, 9'h1FD);
    iss_check("V2_cross_v1", last_cycles, 1'b0);
  endtask

  initial begin
    run_v2_suite("V2", 1'b0);
    prog_cross_v1();
    print_coverage("V2", 1'b0);
    `TB_DONE
  end
endmodule
