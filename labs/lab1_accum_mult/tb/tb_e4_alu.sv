`timescale 1ns/1ps
`include "check.svh"

// Lab 1 Exp 4: alu8, Sel: 000 add, 001 sub, 010 mul. Latency 2 cycles (input register, then output register).
// The result format is an ASSUMPTION (see alu8.sv); confirm it against the handout/instructor.
module tb_e4_alu;
  logic        clk = 1'b0;
  logic        rst_n = 1'b0;
  logic [7:0]  a = 8'h00, b = 8'h00;
  logic [2:0]  sel = 3'b000;
  logic [15:0] y_q;
  int          errors = 0;

  alu8 dut (.clk(clk), .rst_n(rst_n), .a(a), .b(b), .sel(sel), .y_q(y_q));

  always #5 clk = ~clk;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_e4_alu);
  end
`endif

  initial begin
    #200000;
    $fatal(1, "TIMEOUT");
  end

  string n;

  // Call while at a negedge.
  task automatic op(input logic [7:0] av, input logic [7:0] bv, input logic [2:0] sv,
                    input logic [15:0] ey, input string name);
    a = av; b = bv; sel = sv;
    @(posedge clk); @(negedge clk);
    @(posedge clk); @(negedge clk);
    n = name; `CHECK(n, ey, y_q)
  endtask

  int mism;
  logic [7:0]  ra, rb;
  logic [2:0]  rs;
  logic [15:0] ey;

  initial begin
    @(posedge clk); @(posedge clk); @(negedge clk);
    n = "T01_reset_y"; `CHECK(n, 16'h0000, y_q)
    rst_n = 1'b1;

    //     a      b      sel     y exp
    op(8'd3,   8'd5,   3'b000, 16'd8,      "T02_add_3_5");
    op(8'hFF,  8'h01,  3'b000, 16'h0100,   "T03_add_FF_01_carry");
    op(8'h7F,  8'h01,  3'b000, 16'h0080,   "T04_add_7F_01");
    op(8'd5,   8'd3,   3'b001, 16'd2,      "T05_sub_5_3");
    op(8'd3,   8'd5,   3'b001, 16'hFFFE,   "T06_sub_3_5_negative");
    op(8'd0,   8'd0,   3'b001, 16'h0000,   "T07_sub_0_0");
    op(8'd0,   8'hFF,  3'b001, 16'hFF01,   "T08_sub_0_FF");
    op(8'hFF,  8'h00,  3'b001, 16'h00FF,   "T09_sub_FF_0");
    op(8'd12,  8'd11,  3'b010, 16'd132,    "T10_mul_12_11");
    op(8'hFF,  8'hFF,  3'b010, 16'hFE01,   "T11_mul_FF_FF");
    op(8'd0,   8'hFF,  3'b010, 16'h0000,   "T12_mul_0_FF");
    op(8'hAB,  8'hCD,  3'b011, 16'h0000,   "T13_sel011_zero");
    op(8'hAB,  8'hCD,  3'b111, 16'h0000,   "T14_sel111_zero");

    // Random 300 operations against the model
    mism = 0;
    for (int i = 0; i < 300; i++) begin
      ra = 8'($urandom);
      rb = 8'($urandom);
      rs = 3'($urandom_range(0, 2));
      a = ra; b = rb; sel = rs;
      @(posedge clk); @(negedge clk);
      @(posedge clk); @(negedge clk);
      case (rs)
        3'b000:  ey = 16'(ra) + 16'(rb);
        3'b001:  ey = 16'(ra) - 16'(rb);
        default: ey = 16'(ra) * 16'(rb);
      endcase
      if (y_q !== ey) begin
        mism++;
        $display("FAIL rand i=%0d a=%0h b=%0h sel=%0b got=%0h exp=%0h", i, ra, rb, rs, y_q, ey);
      end
    end
    n = "T15_random_300_mismatch"; `CHECK(n, 0, mism)

    `TB_DONE
  end
endmodule
