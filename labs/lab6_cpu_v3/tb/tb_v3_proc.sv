`timescale 1ns/1ps
`include "check.svh"
`include "cpu9_isa.svh"

// Lab 6: kiểm proc V3 = V2 + FPU 9 bit + lệnh addf Rx,Ry (Rx <- Rx +f Ry).
//   V3-T07: chạy lại toàn bộ bộ V2 (regression, common/cpu9_tb_harness.svh).
//   V3-T06: addf với vector tính tay + vector ngẫu nhiên (seed cố định), kỳ vọng từ fpu9_model.svh.
//           Cặp nào rơi vào tràn trên (kết quả không xác định theo chính sách) thì bỏ qua và in INFO.
//   addf Rx,Rx; add/sub sau addf vẫn đúng (Gout chọn đúng nguồn).
//   mvnz sau addf: ASSUMPTION MVNZ_G_ONLY = 1 nghĩa là mvnz chỉ xét G của add/sub, KHÔNG xét kết quả FPU.
//   Nếu bạn chọn khác, đặt MVNZ_G_ONLY = 0 (TB bỏ kiểm điểm này) và ghi lý do trong README.
module tb_v3_proc;
  import cpu9_isa::*;
  parameter int         GUARD       = 0;
  parameter bit         UF_FLUSH    = 1;
  parameter logic [8:0] ZERO_CODE    = 9'h000;
  parameter logic [8:0] OV_CODE      = 9'h000;
  parameter bit         CHECK_OV_CPU = 1;
  parameter int         E_MAX        = 14;
  parameter bit         MVNZ_G_ONLY  = 1;
  parameter int         N_RANDOM     = 16;

  int errors = 0;

`define HAS_FPU9
`include "cpu9_tb_harness.svh"
`include "fpu9_model.svh"

  proc dut (.DIN(DIN), .Resetn(Resetn), .Clock(Clock), .Run(Run), .DOUT(DOUT), .ADDR(ADDR), .W(W));

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_v3_proc);
  end
`endif

  initial begin
    #4000000;
    $fatal(1, "TIMEOUT");
  end

  // addf cho danh sách cặp (a, b): mem[100 + k] = a +f b
  logic [8:0] pa [$], pb [$];

  task automatic prog_addf_vectors(input string tag);
    asm_clear();
    MVI(6, 9'h100);
    MVI(5, 9'h001);
    foreach (pa[k]) begin
      MVI(0, pa[k]);
      MVI(1, pb[k]);
      I(OP_ADDF, 0, 1);
      I(OP_ST,   0, 6);
      I(OP_ADD,  6, 5);
    end
    HALT(6);
    if (ap > 9'h100) $fatal(1, "chương trình addf quá dài (%0d từ), giảm N_RANDOM", ap);
    run_prog({tag, "_addf_vectors"}, 9'h100, 9'(256 + pa.size() - 1));
    foreach (pa[k]) begin
      logic [8:0] r;
      void'(fpu9_cpu_result(pa[k], pb[k], r));
      expect_mem($sformatf("%s_addf_%0d_%h_plus_%h", tag, k, pa[k], pb[k]), 9'(256 + k), r);
    end
    iss_check({tag, "_addf_vectors"}, last_cycles, 1'b1);
  endtask

  // addf Rx,Rx; add sau addf; mvnz sau addf
  task automatic prog_addf_mix(input string tag);
    asm_clear();
    MVI(2, 9'h070);
    I(OP_ADDF, 2, 2);         // 1.0 + 1.0 = 2.0 (080)
    MVI(3, 9'h003);
    I(OP_ADD,  3, 3);         // 6: Gout phải chọn bộ cộng nguyên, không phải FPU
    MVI(4, 9'h001);
    I(OP_SUB,  4, 4);         // R4 = 0, G = 0
    MVI(1, 9'h078);
    MVI(0, 9'h070);
    I(OP_ADDF, 1, 0);         // 1.5 + 1.0 = 2.5 (084), kết quả FPU khác 0
    MVI(0, 9'h0AA);
    I(OP_MVNZ, 0, 3);         // MVNZ_G_ONLY: G = 0 -> không thực hiện, R0 giữ 0AA
    MVI(6, 9'h100);  I(OP_ST, 2, 6);
    MVI(6, 9'h101);  I(OP_ST, 3, 6);
    MVI(6, 9'h102);  I(OP_ST, 1, 6);
    MVI(6, 9'h103);  I(OP_ST, 0, 6);
    HALT(6);
    run_prog({tag, "_addf_mix"}, 9'h100, 9'h103);
    expect_mem({tag, "_addf_RxRx_1_1"},       9'h100, 9'h080);
    expect_mem({tag, "_add_after_addf"},      9'h101, 9'h006);
    expect_mem({tag, "_addf_1.5_1"},          9'h102, 9'h084);
    if (MVNZ_G_ONLY)
      expect_mem({tag, "_mvnz_ignores_fpu"},  9'h103, 9'h0AA);
    iss_check({tag, "_addf_mix"}, last_cycles, 1'b1);
  endtask

  initial begin
    // vector tính tay (giống tb_fpu9 T01, T03, T04, T07, T08 và 0.75 + 0.75)
    pa.push_back(9'h070); pb.push_back(9'h070);   // 1 + 1 = 2          -> 080
    pa.push_back(9'h068); pb.push_back(9'h168);   // 0.75 + -0.75 = 0   -> ZERO_CODE
    pa.push_back(9'h18B); pb.push_back(9'h068);   // -3.375 + 0.75      -> 185
    pa.push_back(9'h0A0); pb.push_back(9'h071);   // 8 + 1.0625         -> 0A2
    pa.push_back(9'h0A0); pb.push_back(9'h171);   // 8 + -1.0625        -> 09C (GUARD = 0)
    pa.push_back(9'h068); pb.push_back(9'h068);   // 0.75 + 0.75 = 1.5  -> 078
    pa.push_back(9'h0EF); pb.push_back(9'h0EF);   // tràn trên          -> không kiểm
    for (int k = 0; k < N_RANDOM; k++) begin
      pa.push_back(9'($urandom));
      pb.push_back(9'($urandom));
    end

    run_v2_suite("V3reg", 1'b1);
    prog_addf_vectors("V3");
    prog_addf_mix("V3");
    print_coverage("V3", 1'b1);
    `TB_DONE
  end
endmodule
