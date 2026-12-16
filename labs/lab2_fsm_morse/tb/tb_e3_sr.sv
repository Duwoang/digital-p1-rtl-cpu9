`timescale 1ns/1ps
`include "check.svh"

// Exp3: kiểm seq_detect_sr (hai thanh ghi dịch 4 bit + mạch tổ hợp ra z).
// Yêu cầu: z giống HỆT FSM Exp1 (cùng model run-length), kể cả ngay sau reset:
//   z = 1 khi 4 bit gần nhất (tính từ sau reset) giống nhau. Ngay sau reset z phải = 0.
//   -> nếu cả hai thanh ghi reset về 0000 thì z = 1 ngay sau reset và T01 FAIL (README, OPEN 5).
// Ngoài z, kiểm thêm: sau >= 4 xung không reset, q1 và q0 đều bằng 4 bit w gần nhất
// (q[0] = bit mới nhất, q[3] = bit cũ nhất), không phụ thuộc giá trị reset bạn chọn.
// Quy ước thời gian: đổi input ngay sau negedge, kiểm tại negedge kế tiếp.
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

  // ---------------- model tham chiếu (giống Exp1) ----------------
  int         run   = 0;        // số bit giống nhau liên tiếp, bão hòa ở 4
  logic       last  = 1'b0;
  int         valid = 0;        // số xung không reset liên tiếp (bão hòa ở 4)
  logic [3:0] hist  = '0;       // 4 bit w gần nhất, hist[0] = mới nhất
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
    // T01: reset, z phải = 0 (khác FSM thì Exp3 không thay được Exp1)
    resetn = 1'b0; w = 1'b0;
    repeat (2) @(negedge clk);
    model_update(1'b0, 1'b0);
    chk("T01_reset_z0", 1'b0);

    // T02: 1 bit 0 ngay sau reset chưa đủ 4 -> z = 0 (bắt lỗi thanh ghi "0s" reset về 0000)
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

    // T04: xen kẽ không bao giờ lên 1
    step(1, 0); step(1, 1); step(1, 0); step(1, 1);
    chk("T04_alternating_z0", 1'b0);

    // T05: ngắt chuỗi ở bit thứ 3
    step(1, 1); step(1, 1); step(1, 0); step(1, 1);
    chk("T05_broken_run_z0", 1'b0);

    // T06: reset đồng bộ khi z = 1: chưa đổi trước posedge, về 0 sau posedge
    step(1, 0); step(1, 0); step(1, 0); step(1, 0);
    chk("T06a_z1_before_reset", 1'b1);
    resetn = 1'b0; w = 1'b0; #1;
    chk("T06b_reset_is_synchronous", 1'b1);
    @(negedge clk);
    model_update(1'b0, 1'b0);
    chk("T06c_reset_z0", 1'b0);

    // T07: sau reset, 3 bit 1 chưa đủ (bắt lỗi thanh ghi "1s" reset về 1111)
    step(1, 1); step(1, 1); step(1, 1);
    chk("T07_three_ones_after_reset_z0", 1'b0);

    // T08: ngẫu nhiên, 75% giữ bit cũ, ~1/64 chu kỳ có reset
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
