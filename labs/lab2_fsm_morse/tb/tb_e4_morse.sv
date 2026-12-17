`timescale 1ns/1ps
`include "check.svh"

// Exp4: checks part4 (Morse encoder for the first 8 letters) AT PIN LEVEL: only LEDR is observed, not state names,
// so it works with any FSM design. HALF_SEC is small for fast simulation (1 "half second" = HALF_SEC cycles).
// Check contract (must match the README, ASSUMPTION section):
//   - Pressing KEY1 (active-low) -> emits ALL morse_length symbols of the letter selected by SW (letter E: 1 pulse).
//   - The first symbol is the LSB of morse_code (Pre-Lab Ex5 table). dot -> LEDR0, dash -> LEDR1.
//   - Each pulse is on for exactly HALF_SEC cycles; the gap between pulses is exactly HALF_SEC cycles (1 s period).
//     A deviation of TOL cycles is allowed (default 0).
//   - Both LEDs are never on together. Nothing is emitted before KEY1 is pressed.
//   - Changing SW after KEY1 was pressed does not change the letter being sent (the code is loaded into the shift register).
//   - KEY0 is an ASYNCHRONOUS reset: the LEDs turn off immediately, without waiting for a clock edge; then idle.
module tb_e4_morse;
  localparam int HALF = 4;     // HALF_SEC value used in simulation
  parameter  int TOL  = 0;

  logic       clk = 1'b0;
  logic [2:0] SW  = 3'b000;
  logic [1:0] KEY = 2'b10;     // KEY0 = 0: in reset; KEY1 = 1: not pressed
  logic [1:0] LEDR;
  int         errors = 0;

  part4 #(.HALF_SEC(HALF)) dut (.SW(SW), .KEY(KEY), .CLOCK_50(clk), .LEDR(LEDR));

  always #5 clk = ~clk;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_e4_morse);
  end
`endif

  initial begin
    #2000000;
    $fatal(1, "TIMEOUT");
  end

  // Pre-Lab Ex5 table (dot = 0, dash = 1, LSB sent first): independent of your RTL.
  function automatic logic [3:0] code_of(input logic [2:0] sw);
    case (sw)
      3'd0: return 4'b0010;  3'd1: return 4'b0001;  3'd2: return 4'b0101;  3'd3: return 4'b0001;
      3'd4: return 4'b0000;  3'd5: return 4'b0100;  3'd6: return 4'b0011;  default: return 4'b0000;
    endcase
  endfunction
  function automatic int len_of(input logic [2:0] sw);
    case (sw)
      3'd0: return 2;  3'd1: return 4;  3'd2: return 4;  3'd3: return 3;
      3'd4: return 1;  3'd5: return 4;  3'd6: return 3;  default: return 4;
    endcase
  endfunction

  // ---------------- monitor: records each LED pulse, sampled at negedge ----------------
  int   p_led [$];             // 0 = dot (LEDR0), 1 = dash (LEDR1)
  int   p_len [$];             // number of cycles on
  int   p_gap [$];             // number of cycles off right before this pulse
  int   on_cnt = 0, off_cnt = 0, cur_led = -1;
  bit   mon_en = 1'b0;

  always @(negedge clk) begin
    if (LEDR === 2'b11 || $isunknown(LEDR)) begin
      $display("FAIL led_illegal LEDR=%b @%0t", LEDR, $time);
      errors++;
    end
    if (mon_en) begin
      if (LEDR == 2'b00) begin
        if (cur_led >= 0) begin p_led.push_back(cur_led); p_len.push_back(on_cnt); cur_led = -1; off_cnt = 0; end
        off_cnt++;
      end else begin
        if (cur_led < 0) begin cur_led = LEDR[1] ? 1 : 0; on_cnt = 0; p_gap.push_back(off_cnt); end
        else if ((LEDR[1] ? 1 : 0) != cur_led) begin
          $display("FAIL led_switch_without_gap @%0t", $time); errors++;
        end
        on_cnt++;
      end
    end
  end

  task automatic clear_mon();
    p_led.delete(); p_len.delete(); p_gap.delete();
    cur_led = -1; on_cnt = 0; off_cnt = 0;
  endtask

  // Press KEY1 for two cycles, then release. Call while at a negedge.
  task automatic press_start();
    KEY[1] = 1'b0;
    repeat (2) @(negedge clk);
    KEY[1] = 1'b1;
  endtask

  // Send one letter and check the pulse train. sw_after: the SW value set right after releasing KEY1.
  task automatic send_and_check(input string name, input logic [2:0] sw, input logic [2:0] sw_after);
    int n, budget, bad;
    logic [3:0] code;
    code = code_of(sw); n = len_of(sw);
    SW = sw;
    @(negedge clk);
    clear_mon(); mon_en = 1'b1;
    press_start();
    SW = sw_after;
    budget = (n + 3) * 2 * HALF + 8;          // enough for n pulses + waiting for the first tick
    repeat (budget) @(negedge clk);
    repeat (4 * HALF) @(negedge clk);         // extra silence: catches extra pulses
    mon_en = 1'b0;
    bad = 0;
    if (p_led.size() != n) begin
      $display("FAIL %s so_xung exp=%0d got=%0d", name, n, p_led.size()); bad++;
    end
    for (int i = 0; i < p_led.size() && i < n; i++) begin
      if (p_led[i] != int'(code[i])) begin
        $display("FAIL %s xung%0d exp=%0s got=%0s", name, i, code[i] ? "dash" : "dot", (p_led[i] != 0) ? "dash" : "dot"); bad++;
      end
      if (p_len[i] < HALF - TOL || p_len[i] > HALF + TOL) begin
        $display("FAIL %s xung%0d sang=%0d chu ky, exp=%0d", name, i, p_len[i], HALF); bad++;
      end
      if (i > 0 && (p_gap[i] < HALF - TOL || p_gap[i] > HALF + TOL)) begin
        $display("FAIL %s xung%0d tat_truoc=%0d chu ky, exp=%0d", name, i, p_gap[i], HALF); bad++;
      end
    end
    if (bad == 0) $display("PASS %s", name);
    errors += bad;
  endtask

  initial begin
    // T01: reset then release, KEY1 not pressed -> no LED may turn on
    KEY = 2'b10;
    repeat (3) @(negedge clk);
    KEY[0] = 1'b1;
    clear_mon(); mon_en = 1'b1;
    repeat (6 * HALF) @(negedge clk);
    mon_en = 1'b0;
    `CHECK("T01_idle_no_pulse", 0, p_led.size())

    // T02..T09: all 8 letters A..H
    send_and_check("T02_A_dot_dash",        3'd0, 3'd0);
    send_and_check("T03_B_dash_dot_dot_dot",3'd1, 3'd1);
    send_and_check("T04_C_dash_dot_dash_dot",3'd2, 3'd2);
    send_and_check("T05_D_dash_dot_dot",    3'd3, 3'd3);
    send_and_check("T06_E_single_dot",      3'd4, 3'd4);
    send_and_check("T07_F_dot_dot_dash_dot",3'd5, 3'd5);
    send_and_check("T08_G_dash_dash_dot",   3'd6, 3'd6);
    send_and_check("T09_H_four_dots",       3'd7, 3'd7);

    // T10: change SW right after the press -> still sends the old letter (C), not the new one (E)
    send_and_check("T10_sw_change_ignored", 3'd2, 3'd4);

    // T11: asynchronous reset while an LED is on
    SW = 3'd7; @(negedge clk);
    press_start();
    wait (LEDR != 2'b00);
    @(posedge clk); #2;                        // between two clock edges
    KEY[0] = 1'b0; #1;
    `CHECK("T11a_async_reset_led_off_immediately", 2'b00, LEDR)
    @(negedge clk); @(negedge clk);
    KEY[0] = 1'b1;
    clear_mon(); mon_en = 1'b1;
    repeat (6 * HALF) @(negedge clk);
    mon_en = 1'b0;
    `CHECK("T11b_idle_after_reset", 0, p_led.size())

    // T12: after reset, sending works normally again
    send_and_check("T12_A_after_reset", 3'd0, 3'd0);

    `TB_DONE
  end
endmodule
