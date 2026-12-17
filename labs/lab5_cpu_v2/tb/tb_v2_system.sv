`timescale 1ns/1ps
`include "check.svh"

// Lab 5: kiểm top_sys = proc + ram128x9 + thanh ghi LED + giải mã A8A7, chạy mem/led_count.hex.
// Kỳ vọng: LEDR lần lượt 0, 1, 2, ... (mỗi lần đổi tăng đúng 1).
// Run được đổi LỆCH pha clock (bất đồng bộ) để có ý nghĩa với sync2. Cần tạo lại led_count.hex
// (scripts/asm9.py) nếu sửa chương trình; DELAY nhỏ để mô phỏng nhanh.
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
    #53 Resetn = 1'b1;          // nhả reset lệch pha
    #37 Run    = 1'b1;          // Run bất đồng bộ

    c = 0;                      // chờ lần ghi LED đầu tiên (LEDR = 0)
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
      $display("INFO LEDR = %0d sau %0d chu kỳ", LEDR, c);
      prev = LEDR;
    end

    // Kiểm trắng (white-box) mảng RAM biên 07F đã được led_count.asm ghi đúng 07F;
    // nếu sau này thay ram128x9 bằng IP Catalog (altsyncram) thì cần bỏ dòng white-box này.
    `CHECK("SYS_ram_07F_boundary", 9'h07F, dut.u_ram.mem[7'h7F])

    // Run = 0: CPU phải dừng (LEDR không đổi)
    Run = 1'b0;
    repeat (20) @(negedge Clock);    // sync2 + lệnh đang chạy dở hoàn tất
    prev = LEDR;
    repeat (500) @(negedge Clock);
    `CHECK("SYS_run0_holds_led", prev, LEDR)
    `TB_DONE
  end
endmodule
