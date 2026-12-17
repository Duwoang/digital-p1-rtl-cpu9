`timescale 1ns/1ps
`include "check.svh"

// Lab 1 Exp 2: accumulator with add_sub (1 = S - A). Carry on subtraction: 1 = no borrow (A <= S).
module tb_e2_addsub;
  logic       clk = 1'b0;
  logic       rst_n = 1'b0;
  logic [7:0] a = 8'h00;
  logic       add_sub = 1'b0;
  logic [7:0] a_q, s_q;
  logic       c_q, v_q;
  int         errors = 0;

  accum8 dut (.clk(clk), .rst_n(rst_n), .a(a), .add_sub(add_sub),
              .a_q(a_q), .s_q(s_q), .c_q(c_q), .v_q(v_q));

  always #5 clk = ~clk;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_e2_addsub);
  end
`endif

  initial begin
    #200000;
    $fatal(1, "TIMEOUT");
  end

  string n;

  task automatic step(input logic [7:0] av, input logic sub, input string name,
                      input logic [7:0] es, input logic ec, input logic ev);
    a = av;
    add_sub = sub;
    @(posedge clk);
    @(negedge clk);
    n = {name, "_s"}; `CHECK(n, es, s_q)
    n = {name, "_c"}; `CHECK(n, ec, c_q)
    n = {name, "_v"}; `CHECK(n, ev, v_q)
  endtask

  task automatic async_reset;
    rst_n = 1'b0;
    #1;
    n = "async_reset_s"; `CHECK(n, 8'h00, s_q)
    rst_n = 1'b1;
  endtask

  logic [7:0] m_s;
  logic       m_c, m_v;
  logic [7:0] be;
  logic [8:0] t;
  int         mism;

  initial begin
    @(negedge clk);
    @(negedge clk);
    rst_n = 1'b1;

    //                A     sub  name                     S      C    V
    step(8'h01, 1'b1, "T01_0_minus_1",           8'hFF, 1'b0, 1'b0);  // borrow -> carry = 0
    step(8'h01, 1'b1, "T02_minus1_minus_1",      8'hFE, 1'b1, 1'b0);

    async_reset();
    step(8'h80, 1'b0, "T03_load_80",             8'h80, 1'b0, 1'b0);
    step(8'h01, 1'b1, "T04_80_minus_01_ovf",     8'h7F, 1'b1, 1'b1);  // -128-1 -> overflow
    step(8'hFF, 1'b1, "T05_7F_minus_FF_ovf",     8'h80, 1'b0, 1'b1);  // 127-(-1)=128 -> overflow
    step(8'h80, 1'b1, "T06_80_minus_80",         8'h00, 1'b1, 1'b0);
    step(8'h80, 1'b1, "T07_0_minus_80_ovf",      8'h80, 1'b0, 1'b1);  // 0-(-128)=128 -> overflow
    step(8'h00, 1'b1, "T08_sub_zero",            8'h80, 1'b1, 1'b0);  // subtract 0: unchanged, carry=1
    step(8'h80, 1'b0, "T09_add_after_sub",       8'h00, 1'b1, 1'b1);  // 80+80, back to add mode

    // Random mixed add/sub, 400 cycles against the model
    async_reset();
    m_s = 8'h00; m_c = 1'b0; m_v = 1'b0; mism = 0;
    for (int i = 0; i < 400; i++) begin
      a       = 8'($urandom);
      add_sub = 1'($urandom);
      be = a ^ {8{add_sub}};
      t  = {1'b0, m_s} + {1'b0, be} + {8'b0, add_sub};
      m_v = (m_s[7] == be[7]) && (t[7] != m_s[7]);
      m_c = t[8];
      m_s = t[7:0];
      @(posedge clk);
      @(negedge clk);
      if (s_q !== m_s || c_q !== m_c || v_q !== m_v) begin
        mism++;
        $display("FAIL rand i=%0d a=%0h sub=%0b got s=%0h c=%0b v=%0b exp s=%0h c=%0b v=%0b",
                 i, a, add_sub, s_q, c_q, v_q, m_s, m_c, m_v);
      end
    end
    n = "T10_random_400_mismatch"; `CHECK(n, 0, mism)

    `TB_DONE
  end
endmodule
