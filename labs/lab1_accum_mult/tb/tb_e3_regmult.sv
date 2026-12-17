`timescale 1ns/1ps
`include "check.svh"

// Lab 1 Exp 3: reg_mult8: load A (ea), load B (eb), then wait for p_q.
// Latency: a_q/b_q load at posedge 1-2, p_q holds A*B after posedge 3. SYNCHRONOUS reset (checked on purpose).
module tb_e3_regmult;
  logic        clk = 1'b0;
  logic        rst_n = 1'b0;
  logic [7:0]  d = 8'h00;
  logic        ea = 1'b0, eb = 1'b0;
  logic [7:0]  a_q, b_q;
  logic [15:0] p_q;
  int          errors = 0;

  reg_mult8 dut (.clk(clk), .rst_n(rst_n), .d(d), .ea(ea), .eb(eb),
                 .a_q(a_q), .b_q(b_q), .p_q(p_q));

  always #5 clk = ~clk;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_e3_regmult);
  end
`endif

  initial begin
    #200000;
    $fatal(1, "TIMEOUT");
  end

  string       n;
  logic [15:0] e;

  // Load A then B; then set d = 5A with ea=eb=0 to prove the enables really block writes. Call while at a negedge.
  task automatic mul(input logic [7:0] av, input logic [7:0] bv, input string name);
    d = av; ea = 1'b1; eb = 1'b0;
    @(posedge clk); @(negedge clk);
    d = bv; ea = 1'b0; eb = 1'b1;
    @(posedge clk); @(negedge clk);
    d = 8'h5A; ea = 1'b0; eb = 1'b0;
    @(posedge clk); @(negedge clk);
    e = 16'(av) * 16'(bv);
    n = {name, "_a"}; `CHECK(n, av, a_q)
    n = {name, "_b"}; `CHECK(n, bv, b_q)
    n = {name, "_p"}; `CHECK(n, e, p_q)
  endtask

  int mism;
  logic [7:0] ra, rb;

  initial begin
    @(posedge clk); @(posedge clk); @(negedge clk);
    n = "T01_reset_a"; `CHECK(n, 8'h00, a_q)
    n = "T01_reset_b"; `CHECK(n, 8'h00, b_q)
    n = "T01_reset_p"; `CHECK(n, 16'h0000, p_q)
    rst_n = 1'b1;

    mul(8'd12,  8'd11,  "T02_12x11");       // the 132 example in Pre-Lab 1
    mul(8'd0,   8'd0,   "T03_0x0");
    mul(8'd1,   8'd1,   "T04_1x1");
    mul(8'hFF,  8'hFF,  "T05_FFxFF");       // largest: FE01
    mul(8'hFF,  8'd0,   "T06_FFx0");
    mul(8'd128, 8'd2,   "T07_128x2");       // = 256, needs bit 8
    mul(8'hAB,  8'hCD,  "T08_ABxCD");       // = 88EF

    // SYNCHRONOUS reset: drop rst_n at negedge; 1 ns later the value must STILL be there, cleared only after the posedge.
    mul(8'd7, 8'd9, "T09_pre_reset_7x9");
    rst_n = 1'b0;
    #1;
    n = "T10_sync_reset_not_yet_p"; `CHECK(n, 16'd63, p_q)
    n = "T10_sync_reset_not_yet_a"; `CHECK(n, 8'd7, a_q)
    @(posedge clk); @(negedge clk);
    n = "T11_sync_reset_a"; `CHECK(n, 8'h00, a_q)
    n = "T11_sync_reset_b"; `CHECK(n, 8'h00, b_q)
    n = "T11_sync_reset_p"; `CHECK(n, 16'h0000, p_q)
    rst_n = 1'b1;

    // Random 100 pairs
    mism = 0;
    for (int i = 0; i < 100; i++) begin
      ra = 8'($urandom);
      rb = 8'($urandom);
      d = ra; ea = 1'b1; eb = 1'b0;
      @(posedge clk); @(negedge clk);
      d = rb; ea = 1'b0; eb = 1'b1;
      @(posedge clk); @(negedge clk);
      ea = 1'b0; eb = 1'b0;
      @(posedge clk); @(negedge clk);
      e = 16'(ra) * 16'(rb);
      if (a_q !== ra || b_q !== rb || p_q !== e) begin
        mism++;
        $display("FAIL rand i=%0d a=%0h b=%0h got p=%0h exp=%0h", i, ra, rb, p_q, e);
      end
    end
    n = "T12_random_100_mismatch"; `CHECK(n, 0, mism)

    `TB_DONE
  end
endmodule
