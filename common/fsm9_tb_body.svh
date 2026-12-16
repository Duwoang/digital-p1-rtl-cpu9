// Phần chung của 3 testbench FSM 9 trạng thái (Lab 2 Exp1 Table 1, Exp1 Table 2, Exp2).
// File gọi (tb_e1_fsm, tb_e1_fsm0, tb_e2_fsm_bin) khai báo trước khi `include:
//   localparam int YW                              độ rộng mã trạng thái y
//   function automatic logic [YW-1:0] code_of(int s)  mã của trạng thái s (0 = A ... 8 = I) theo bảng của đề
//   `define FSM_DUT <tên module>
// Quy ước thời gian: đổi input ngay sau negedge, kiểm output tại negedge kế tiếp (sau đúng 1 posedge).
// Hai lớp kiểm:
//   T01..T08: chuỗi trạng thái tính tay (A, B, ..., I), đổi ra mã bằng code_of (bảng của đề).
//   T09: 20000 chu kỳ ngẫu nhiên so với model. Model KHÔNG dùng bảng chuyển trạng thái: chỉ đếm độ dài
//        chuỗi bit giống nhau liên tiếp (bão hòa ở 4), nên không sai chung kiểu với RTL.

  localparam int A = 0, B = 1, C = 2, D = 3, E = 4, F = 5, G = 6, H = 7, I = 8;

  logic          clk    = 1'b0;
  logic          resetn = 1'b0;
  logic          w      = 1'b0;
  logic [YW-1:0] y;
  logic          z;
  int            errors = 0;

  `FSM_DUT dut (.clk(clk), .resetn(resetn), .w(w), .y(y), .z(z));

  always #5 clk = ~clk;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars;
  end
`endif

  initial begin
    #1000000;
    $fatal(1, "TIMEOUT");
  end

  // ---------------- model tham chiếu ----------------
  int         run    = 0;       // 0: chưa nhận bit nào (A); 1..4: số bit giống nhau liên tiếp
  logic       last   = 1'b0;    // bit của chuỗi hiện tại
  logic [8:0] seen   = '0;      // các trạng thái đã đi qua (theo model)
  int         z_high = 0;

  // trạng thái theo model: A khi chưa có bit; B..E cho chuỗi 0; F..I cho chuỗi 1
  function automatic int model_state(input int r, input logic l);
    if (r == 0)  return A;
    else if (!l) return r;          // B..E
    else         return r + 4;      // F..I
  endfunction

  task automatic model_update(input logic rn, input logic wi);
    if (!rn)               begin run = 0; last = 1'b0; end
    else if (run == 0)     begin run = 1; last = wi; end
    else if (wi === last)  begin if (run < 4) run++; end
    else                   begin run = 1; last = wi; end
  endtask

  // Một xung clock: áp input, đợi negedge kế tiếp, cập nhật model và so DUT với model.
  task automatic step(input logic rn, input logic wi);
    int s;
    resetn = rn;
    w      = wi;
    @(negedge clk);
    model_update(rn, wi);
    s = model_state(run, last);
    seen[s] = 1'b1;
    if (run == 4) z_high++;
    if (y !== code_of(s) || z !== (run == 4)) begin
      $display("FAIL model_mismatch exp y=%b z=%b got y=%b z=%b @%0t", code_of(s), (run == 4), y, z, $time);
      errors++;
    end
  endtask

  // Kiểm với trạng thái tính tay (bằng chứng độc lập với model).
  task automatic chk(input string name, input int s, input logic ze);
    if (y !== code_of(s) || z !== ze) begin
      $display("FAIL %s exp y=%b z=%b got y=%b z=%b @%0t", name, code_of(s), ze, y, z, $time);
      errors++;
    end else begin
      $display("PASS %s", name);
    end
  endtask

  initial begin
    // reset ban đầu: giữ resetn=0 qua 2 xung
    resetn = 1'b0; w = 1'b0;
    repeat (2) @(negedge clk);
    model_update(1'b0, 1'b0);
    chk("T01_reset_to_A", A, 1'b0);

    // T02: 5 bit 0 -> B C D E E ; z = 0 0 0 1 1 (overlap ở xung thứ 5)
    step(1, 0); chk("T02a_B",             B, 1'b0);
    step(1, 0); chk("T02b_C",             C, 1'b0);
    step(1, 0); chk("T02c_D",             D, 1'b0);
    step(1, 0); chk("T02d_E_z1",          E, 1'b1);
    step(1, 0); chk("T02e_E_overlap_z1",  E, 1'b1);

    // T03: 5 bit 1 -> F G H I I ; z = 0 0 0 1 1 (đang ở E, w=1 chuyển sang F)
    step(1, 1); chk("T03a_E_to_F",        F, 1'b0);
    step(1, 1); chk("T03b_G",             G, 1'b0);
    step(1, 1); chk("T03c_H",             H, 1'b0);
    step(1, 1); chk("T03d_I_z1",          I, 1'b1);
    step(1, 1); chk("T03e_I_overlap_z1",  I, 1'b1);

    // T04: thoát khỏi I / chuyển qua lại B-F
    step(1, 0); chk("T04a_I_to_B",        B, 1'b0);
    step(1, 1); chk("T04b_B_to_F",        F, 1'b0);
    step(1, 1); chk("T04c_F_to_G",        G, 1'b0);
    step(1, 0); chk("T04d_G_to_B",        B, 1'b0);

    // T05: ngắt chuỗi giữa chừng: D->F và E->F
    step(1, 0); chk("T05a_C",             C, 1'b0);
    step(1, 0); chk("T05b_D",             D, 1'b0);
    step(1, 1); chk("T05c_D_to_F",        F, 1'b0);
    step(1, 0); step(1, 0); step(1, 0);
    chk("T05d_B_to_D_via_C",              D, 1'b0);   // F->B->C->D
    step(1, 0); chk("T05e_E_z1",          E, 1'b1);
    step(1, 1); chk("T05f_E_to_F_z0",     F, 1'b0);

    // T06: reset đồng bộ: hạ resetn khi đang ở E -> chưa có tác dụng trước xung clock
    step(1, 0); step(1, 0); step(1, 0); step(1, 0);   // F->B->C->D->E
    chk("T06a_in_E",                      E, 1'b1);
    resetn = 1'b0; w = 1'b0; #1;
    chk("T06b_reset_is_synchronous",      E, 1'b1);   // chưa đổi trước posedge
    @(negedge clk);
    model_update(1'b0, 1'b0);
    chk("T06c_reset_to_A",                A, 1'b0);

    // T07: sau reset đếm lại từ đầu: 3 bit 0 mới chỉ tới D, chưa tới E
    step(1, 0); step(1, 0); step(1, 0);
    chk("T07_count_restarts_D",           D, 1'b0);

    // T08: reset ưu tiên hơn w
    step(1, 1); step(1, 1); step(1, 1); step(1, 1);   // D->F->G->H->I
    chk("T08a_in_I",                      I, 1'b1);
    step(0, 1);
    chk("T08b_reset_beats_w",             A, 1'b0);

    // T09: ngẫu nhiên, 75% giữ bit cũ để tạo chuỗi dài, ~1/64 chu kỳ có reset
    seen   = '0;
    z_high = 0;
    for (int i = 0; i < 20000; i++) begin
      logic rn, wi;
      rn = ($urandom_range(0, 63) != 0);
      wi = ($urandom_range(0, 3) == 0) ? ~last : last;
      step(rn, wi);
    end
    $display("INFO random: 20000 chu ky, z=1 trong %0d chu ky", z_high);
    `CHECK("T09a_random_all_9_states_visited", 9'h1FF, seen)
    `CHECK("T09b_random_z_asserted", 1'b1, (z_high > 0))

    `TB_DONE
  end
