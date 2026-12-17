`timescale 1ns/1ps
`include "check.svh"
`include "cpu9_isa.svh"

// Lab 4 Exp1: kiểm proc (CPU V1: mv, mvi, add, sub) theo kiểu HỘP ĐEN, chỉ qua port của đề.
//
// Cách kiểm (không cần nhìn vào tên tín hiệu bên trong DUT):
//   - Mỗi lệnh: ở T0 đặt DIN = mã lệnh và Run = 1; một cạnh lên sau đó IR được nạp.
//     mvi: immediate có trên DIN từ chu kỳ ngay sau (T1). Lệnh khác: DIN = giá trị rác 9'h1AA để bắt lỗi
//     dùng nhầm DIN.
//   - Đếm số chu kỳ sau khi nạp IR cho tới khi Done = 1 (lấy mẫu ở cạnh xuống). Theo Table 2 Pre-Lab 4:
//     mv, mvi xong ở T1 (1 chu kỳ); add, sub xong ở T3 (3 chu kỳ).
//   - Khi Done = 1, BusWires phải là giá trị đang được ghi vào Rx. Vì vậy chuỗi "mv Rk,Rk" ở cuối đọc
//     lại được TẤT CẢ thanh ghi: bằng chứng không có thanh ghi nào bị ghi nhầm.
//   - Giá trị kỳ vọng là hằng số TÍNH TAY trong từng lời gọi (không suy ra từ một model).
//
// Testplan (tài liệu P1 mục 4.6): V1-T01 reset, T02 mv, T03 mvi, T04 add, T05 sub (âm), T06 Rx = Ry và
// lệnh liên tiếp, T07 biên 9 bit, T08 reset giữa lệnh. "fig2" là chuỗi lệnh trong Figure 2 của đề.
module tb_e1_proc;
  import cpu9_isa::*;

  logic [8:0] DIN    = '0;
  logic       Resetn = 1'b0;
  logic       Clock  = 1'b0;
  logic       Run    = 1'b0;
  logic       Done;
  logic [8:0] BusWires;
  int         errors = 0;

  proc dut (.DIN(DIN), .Resetn(Resetn), .Clock(Clock), .Run(Run), .Done(Done), .BusWires(BusWires));

  always #5 Clock = ~Clock;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_e1_proc);
  end
`endif

  initial begin
    #100000;
    $fatal(1, "TIMEOUT");
  end

  logic [8:0] M [0:7];   // giá trị kỳ vọng hiện tại của R0..R7 (chỉ ghi lại các hằng tính tay ở dưới)

  // Thực thi 1 lệnh. exp = giá trị tính tay sẽ được ghi vào Rx (cũng là giá trị trên bus khi Done = 1).
  task automatic exec(input string name, input logic [2:0] op, input int rx, input int ry,
                      input logic [8:0] imm, input logic [8:0] exp);
    int steps, exp_steps;
    exp_steps = (op == OP_ADD || op == OP_SUB) ? 3 : 1;
    @(negedge Clock);                         // FSM đang rỗi ở T0
    if (Done !== 1'b0) begin
      $display("FAIL %s_idle_done exp=0 got=%b @%0t", name, Done, $time);
      errors++;
    end
    DIN = enc(op, rx, ry);
    Run = 1'b1;
    @(negedge Clock);                         // IR đã nạp, FSM ở T1
    Run   = 1'b0;
    DIN   = (op == OP_MVI) ? imm : 9'h1AA;
    #1;                                       // cho logic tổ hợp (bus) cập nhật theo DIN mới
    steps = 1;
    while (Done !== 1'b1 && steps < 6) begin
      @(negedge Clock);
      steps++;
    end
    `CHECK({name, "_steps"}, exp_steps, steps)
    `CHECK({name, "_bus"}, exp, BusWires)
    M[rx] = exp;
  endtask

  initial begin
    // ---- V1-T01: reset, rồi rỗi với Run = 0 -> không có Done ----
    repeat (2) @(negedge Clock);
    `CHECK("V1-T01_reset_done_low", 1'b0, Done)
    Resetn = 1'b1;
    begin
      int seen = 0;
      repeat (4) begin
        @(negedge Clock);
        if (Done !== 1'b0) seen++;
      end
      `CHECK("V1-T01_idle_no_done", 0, seen)
    end

    // ---- fig2: chuỗi lệnh trong Figure 2 của đề ----
    exec("fig2_mvi_R0_5",     OP_MVI, 0, 0, 9'd5, 9'd5);
    exec("fig2_mv_R1_R0",     OP_MV,  1, 0, '0,   9'd5);
    exec("fig2_add_R0_R1",    OP_ADD, 0, 1, '0,   9'd10);
    exec("fig2_sub_R0_R0",    OP_SUB, 0, 0, '0,   9'd0);

    // ---- V1-T03 mvi, kể cả số âm (#-6 = 9'h1FA) ----
    exec("V1-T03_mvi_R2_neg6",  OP_MVI, 2, 0, 9'h1FA, 9'h1FA);
    exec("V1-T03_mvi_R3_0FF",   OP_MVI, 3, 0, 9'h0FF, 9'h0FF);
    exec("V1-T03_mvi_R4_1",     OP_MVI, 4, 0, 9'h001, 9'h001);
    exec("V1-T03_mvi_R5_1FF",   OP_MVI, 5, 0, 9'h1FF, 9'h1FF);
    exec("V1-T03_mvi_R6_0",     OP_MVI, 6, 0, 9'h000, 9'h000);
    exec("V1-T03_mvi_R7_7",     OP_MVI, 7, 0, 9'h007, 9'h007);

    // ---- V1-T02 mv ----
    exec("V1-T02_mv_R1_R3",     OP_MV,  1, 3, '0, 9'h0FF);

    // ---- V1-T07 biên 9 bit ----
    exec("V1-T07_add_0FF_1_eq_100",  OP_ADD, 3, 4, '0, 9'h100);   // nhớ vào bit 8
    exec("V1-T07_add_1FF_1_wrap_0",  OP_ADD, 5, 4, '0, 9'h000);   // tràn 9 bit, mất carry
    exec("V1-T07_sub_0_1_eq_1FF",    OP_SUB, 6, 4, '0, 9'h1FF);   // 0 - 1 = -1

    // ---- V1-T05 sub cho kết quả âm ----
    exec("V1-T05_sub_1_100_eq_101",  OP_SUB, 4, 3, '0, 9'h101);   // 1 - 256 = -255 = 9'h101

    // ---- V1-T04 add có số âm ----
    exec("V1-T04_add_FF_neg6",       OP_ADD, 1, 2, '0, 9'h0F9);   // 255 + (-6) = 249

    // ---- V1-T06 Rx = Ry và lệnh liên tiếp ----
    exec("V1-T06_add_R2_R2",         OP_ADD, 2, 2, '0, 9'h1F4);   // -6 + -6 = -12
    exec("V1-T06_mv_R7_R7",          OP_MV,  7, 7, '0, 9'h007);
    exec("V1-T06_mv_R0_R2",          OP_MV,  0, 2, '0, 9'h1F4);
    exec("V1-T06_mv_R1_R0",          OP_MV,  1, 0, '0, 9'h1F4);

    // ---- V1-T08 reset giữa lệnh add R6,R4 (trong T2, trước khi ghi Rx) ----
    // R6 = 1FF khác G hiện tại (1F4), nên nếu FSM không reset mà chạy tiếp sang T3 thì R6 bị ghi sai.
    @(negedge Clock);
    DIN = enc(OP_ADD, 6, 4);
    Run = 1'b1;
    @(negedge Clock);                 // T1
    Run = 1'b0;
    DIN = 9'h1AA;
    @(negedge Clock);                 // T2
    Resetn = 1'b0;
    repeat (2) @(negedge Clock);
    `CHECK("V1-T08_done_low_in_reset", 1'b0, Done)
    Resetn = 1'b1;
    @(negedge Clock);
    `CHECK("V1-T08_idle_after_reset", 1'b0, Done)
    // R6 không được đổi (vẫn 1FF): đọc lại bằng mv
    exec("V1-T08_R6_unchanged",      OP_MV,  6, 6, '0, 9'h1FF);
    exec("V1-T08_next_instr_ok",     OP_ADD, 7, 4, '0, 9'h108);   // 7 + 257 = 264

    // ---- đọc lại toàn bộ R0..R7 ----
    for (int k = 0; k < 8; k++)
      exec($sformatf("sweep_R%0d", k), OP_MV, k, k, '0, M[k]);

    // ---- ASSUMPTION: opcode chưa dùng (100..111) coi như NOP, bật Done ở T1 và không ghi thanh ghi ----
    begin
      int nop_steps;
      @(negedge Clock);
      DIN = enc(3'b100, 3, 5);
      Run = 1'b1;
      @(negedge Clock);
      Run = 1'b0;
      DIN = 9'h1AA;
      #1;
      nop_steps = 1;
      while (Done !== 1'b1 && nop_steps < 6) begin
        @(negedge Clock);
        nop_steps++;
      end
      `CHECK("V1_unused_op100_done_in_T1", 1, nop_steps)
      for (int k = 0; k < 8; k++)
        exec($sformatf("after_nop_R%0d", k), OP_MV, k, k, '0, M[k]);
    end

    `TB_DONE
  end
endmodule
