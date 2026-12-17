`timescale 1ns/1ps
`include "check.svh"

// Lab 1 Exp 1: accumulator, add_sub = 0. Convention: change inputs at negedge, check at the negedge after the posedge.
// Covers all 4 (carry, overflow) combinations: (0,0) (0,1) (1,0) (1,1) + asynchronous reset + random with a model.
module tb_e1_accum;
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
    $dumpvars(0, tb_e1_accum);
  end
`endif

  initial begin
    #200000;
    $fatal(1, "TIMEOUT");
  end

  string n;

  // One step with a hard-coded expectation. Call while at a negedge.
  task automatic step(input logic [7:0] av, input string name,
                      input logic [7:0] es, input logic ec, input logic ev);
    a = av;
    @(posedge clk);
    @(negedge clk);
    n = {name, "_s"}; `CHECK(n, es, s_q)
    n = {name, "_c"}; `CHECK(n, ec, c_q)
    n = {name, "_v"}; `CHECK(n, ev, v_q)
    n = {name, "_aq"}; `CHECK(n, av, a_q)
  endtask

  // model for the random part
  logic [7:0] m_s;
  logic       m_c, m_v;
  logic [7:0] be;
  logic [8:0] t;
  int         mism;

  initial begin
    // Asynchronous reset held from the start -> outputs must be 0 without any clk edge.
    #2;
    n = "T01_async_reset_s"; `CHECK(n, 8'h00, s_q)
    @(negedge clk);
    rst_n = 1'b1;

    //            A      name                  S      C    V
    step(8'h01, "T02_add_01",             8'h01, 1'b0, 1'b0);
    step(8'h7F, "T03_pos_pos_ovf",        8'h80, 1'b0, 1'b1);  // 01+7F = 80: overflow, no carry
    step(8'h80, "T04_neg_neg_ovf_carry",  8'h00, 1'b1, 1'b1);  // 80+80 = 100: overflow AND carry
    step(8'hFF, "T05_add_minus1",         8'hFF, 1'b0, 1'b0);  // no carry, no overflow
    step(8'h01, "T06_carry_no_ovf",       8'h00, 1'b1, 1'b0);  // FF+01: carry, NO overflow
    step(8'h00, "T07_add_zero",           8'h00, 1'b0, 1'b0);
    step(8'h40, "T08_add_40",             8'h40, 1'b0, 1'b0);
    step(8'h40, "T09_40_plus_40_ovf",     8'h80, 1'b0, 1'b1);
    step(8'hC0, "T10_80_plus_C0",         8'h40, 1'b1, 1'b1);
    step(8'h3F, "T11_40_plus_3F",         8'h7F, 1'b0, 1'b0);

    // Asynchronous reset midway: drop rst_n AT the negedge (far from the clk edge); 1 ns later it must be 0.
    rst_n = 1'b0;
    #1;
    n = "T12_async_reset_mid_s"; `CHECK(n, 8'h00, s_q)
    n = "T12_async_reset_mid_c"; `CHECK(n, 1'b0, c_q)
    n = "T12_async_reset_mid_v"; `CHECK(n, 1'b0, v_q)
    n = "T12_async_reset_mid_aq"; `CHECK(n, 8'h00, a_q)
    rst_n = 1'b1;   // release before the next rising edge

    // Random 300 cycles against the model (carry = bit 8; overflow by comparing signs).
    m_s = 8'h00; m_c = 1'b0; m_v = 1'b0; mism = 0;
    for (int i = 0; i < 300; i++) begin
      a = 8'($urandom);
      be = a ^ {8{add_sub}};
      t  = {1'b0, m_s} + {1'b0, be} + {8'b0, add_sub};
      m_v = (m_s[7] == be[7]) && (t[7] != m_s[7]);
      m_c = t[8];
      m_s = t[7:0];
      @(posedge clk);
      @(negedge clk);
      if (s_q !== m_s || c_q !== m_c || v_q !== m_v) begin
        mism++;
        $display("FAIL rand i=%0d a=%0h got s=%0h c=%0b v=%0b exp s=%0h c=%0b v=%0b",
                 i, a, s_q, c_q, v_q, m_s, m_c, m_v);
      end
    end
    n = "T13_random_300_mismatch"; `CHECK(n, 0, mism)

    `TB_DONE
  end
endmodule
