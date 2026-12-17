`timescale 1ns/1ps
`include "check.svh"
`include "cpu9_isa.svh"

// Lab 5: kiểm proc V2 (fetch từ bộ nhớ, PC = R7, ld/st/mvnz) theo kiểu HỘP ĐEN qua DIN/ADDR/DOUT/W.
// Bao gồm: V2-T01..T09 (run_v2_suite), đối chiếu ISS toàn bộ 512 từ + số chu kỳ,
// địa chỉ biên (000, 1FE), opcode 111 = NOP, và chạy chéo prog_e2.hex của Lab 4.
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

  // Chạy chéo prog_e2.hex (Lab 4): vá mvi R7,#0x0FF (tại từ 10..11) thành NOP vì R7 là PC ở V2,
  // nối thêm st R0..R6 ra vùng 120..126 + HALT rồi đối chiếu toàn bộ với ISS.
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
