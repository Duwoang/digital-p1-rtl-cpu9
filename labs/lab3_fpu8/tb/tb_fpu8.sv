`timescale 1ns/1ps
`include "check.svh"

// Lab 3: checks fpu8_addsub (8-bit floating-point add/subtract, combinational).
// Format: a[7] = sign, a[6:4] = exponent E (bias 3), a[3:0] = fraction F; value = (-1)^S * 1.F * 2^(E-3).
// Two layers of checks:
//   T01..T08: hand-calculated values (evidence independent of the model).
//   T09: exhaustive 256 x 256 x 2 = 131072 combinations against the model below.
// The model uses integer arithmetic on the 5-bit mantissa (1.F) and does NOT copy the RTL structure.
//
// THESE POLICIES MUST MATCH YOUR RTL (documented in the README, ASSUMPTION section):
//   GUARD     : extra bits kept when shifting the smaller operand right. 0 = shifted-out bits are lost (the usual lab design).
//               >= 6 = keep everything, equivalent to "exact add, then truncate".
//   Rounding  : truncate toward 0 on the magnitude. No rounding.
//   Zero      : z = 1, result = ZERO_CODE. Note that 8'h00 is also the code of +0.125; only the z pin tells them apart.
//   Overflow  : exponent after normalization > 6 -> ov = 1, result not checked (not specified by the handout).
//   Underflow : exponent after normalization < 0 -> UF_FLUSH = 1: treated as 0 (z = 1, result = ZERO_CODE, ov = 0);
//               UF_FLUSH = 0: only ov = 0 is checked, not result and z.
// Change these parameters with -G at compile time or edit them here; do NOT edit the model just to make it PASS.
module tb_fpu8;
  parameter int         GUARD     = 0;
  parameter bit         UF_FLUSH  = 1;
  parameter logic [7:0] ZERO_CODE = 8'h00;

  logic [7:0] a = '0, b = '0;
  logic       s = 1'b0;
  logic [7:0] result;
  logic       z, ov;
  int         errors = 0;

  fpu8_addsub dut (.a(a), .b(b), .s(s), .result(result), .z(z), .ov(ov));

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_fpu8);
  end
`endif

  initial begin
    #10000000;
    $fatal(1, "TIMEOUT");
  end

  // ---------------- reference model ----------------
  typedef enum logic [1:0] {C_OK, C_ZERO, C_OV, C_UF} cls_t;

  // Returns the result class; if C_OK, r is the expected 8-bit code.
  function automatic cls_t model(input logic [7:0] x, input logic [7:0] y, input logic sub,
                                 output logic [7:0] r);
    int sx, ex, mx, sy, ey, my;            // sign, exponent, mantissa 1.F times 16 (16..31)
    int sb, eb, mb, ss, es, ms, d;         // larger / smaller
    longint big, sml, sum;
    int p, e_out, f_out;
    sx = int'(x[7]); ex = int'(x[6:4]); mx = 16 + int'(x[3:0]);
    sy = int'(y[7]) ^ int'(sub); ey = int'(y[6:4]); my = 16 + int'(y[3:0]);
    // pick the operand with the larger magnitude (compare exponents first, then mantissas)
    if (ex > ey || (ex == ey && mx >= my)) begin
      sb = sx; eb = ex; mb = mx; ss = sy; es = ey; ms = my;
    end else begin
      sb = sy; eb = ey; mb = my; ss = sx; es = ex; ms = mx;
    end
    d   = eb - es;
    big = longint'(mb) << GUARD;
    sml = (longint'(ms) << GUARD) >> d;     // bits shifted beyond GUARD are lost
    sum = (sb == ss) ? big + sml : big - sml;
    r   = 'x;
    if (sum == 0) return C_ZERO;
    p = 0;
    for (int i = 0; i < 64; i++) if (sum[i]) p = i;   // position of the highest 1 bit
    e_out = eb + (p - (4 + GUARD));
    f_out = (p >= 4) ? int'((sum >> (p - 4)) & 15) : int'((sum << (4 - p)) & 15);
    if (e_out > 6) return C_OV;
    if (e_out < 0) return C_UF;
    r = {1'(sb), 3'(e_out), 4'(f_out)};
    return C_OK;
  endfunction

  // Compare the DUT with a result class and the expected code. Returns 1 on match.
  function automatic bit match(input cls_t c, input logic [7:0] r);
    case (c)
      C_OK:   return (result === r) && (z === 1'b0) && (ov === 1'b0);
      C_ZERO: return (result === ZERO_CODE) && (z === 1'b1) && (ov === 1'b0);
      C_OV:   return (ov === 1'b1);
      default: // C_UF
        return UF_FLUSH ? ((result === ZERO_CODE) && (z === 1'b1) && (ov === 1'b0))
                        : (ov === 1'b0);
    endcase
  endfunction

  // Hand-calculated case: apply inputs, wait for the logic to settle, check result/z/ov.
  task automatic hand(input string name, input logic [7:0] av, input logic [7:0] bv, input logic sv,
                      input logic [7:0] er, input logic ez, input logic eov, input bit check_r = 1);
    a = av; b = bv; s = sv; #1;
    if ((check_r && result !== er) || z !== ez || ov !== eov) begin
      $display("FAIL %s a=%h b=%h s=%b exp r=%h z=%b ov=%b got r=%h z=%b ov=%b @%0t",
               name, av, bv, sv, er, ez, eov, result, z, ov, $time);
      errors++;
    end else begin
      $display("PASS %s", name);
    end
  endtask

  int n_cls [4];
  int mism, shown;
  logic [7:0] er;
  cls_t c;

  initial begin
    // T01..T08: hand-calculated (see docs/spec_fpu8.md, "Hand-calculated vectors")
    hand("T01_add_1_1_eq_2",          8'h30, 8'h30, 1'b0, 8'h40, 1'b0, 1'b0);
    hand("T02_sub_1_1_zero",          8'h30, 8'h30, 1'b1, ZERO_CODE, 1'b1, 1'b0);
    hand("T03_add_0.75_neg0.75_zero", 8'h28, 8'hA8, 1'b0, ZERO_CODE, 1'b1, 1'b0);
    hand("T04_add_neg3.375_0.75",     8'hCB, 8'h28, 1'b0, 8'hC5, 1'b0, 1'b0);   // = -2.625
    hand("T05_sub_0.75_neg0.75",      8'h28, 8'hA8, 1'b1, 8'h38, 1'b0, 1'b0);   // = 1.5
    hand("T06_add_15.5_15.5_ov",      8'h6F, 8'h6F, 1'b0, 8'h00, 1'b0, 1'b1, 0);
    hand("T07_add_8_1.0625_trunc",    8'h60, 8'h31, 1'b0, 8'h62, 1'b0, 1'b0);   // 9.0625 -> 9.0
    // T08 depends on GUARD: 8 - 1.0625 = 6.9375; GUARD=0 gives 7.0 (5C), keeping all bits gives 6.75 (5B)
    hand("T08_sub_8_1.0625_guard",    8'h60, 8'h31, 1'b1, (GUARD == 0) ? 8'h5C : 8'h5B, 1'b0, 1'b0);

    // T09: exhaustive against the model
    mism = 0; shown = 0;
    foreach (n_cls[i]) n_cls[i] = 0;
    for (int i = 0; i < 256; i++)
      for (int j = 0; j < 256; j++)
        for (int k = 0; k < 2; k++) begin
          a = 8'(i); b = 8'(j); s = 1'(k); #1;
          c = model(a, b, s, er);
          n_cls[c]++;
          if (!match(c, er)) begin
            mism++;
            if (shown < 20) begin
              shown++;
              $display("FAIL exh a=%h b=%h s=%b class=%s exp r=%h got r=%h z=%b ov=%b",
                       a, b, s, c.name(), er, result, z, ov);
            end
          end
        end
    $display("INFO exhaustive (GUARD=%0d, UF_FLUSH=%0d): ok=%0d zero=%0d ov=%0d uf=%0d mismatch=%0d",
             GUARD, UF_FLUSH, n_cls[C_OK], n_cls[C_ZERO], n_cls[C_OV], n_cls[C_UF], mism);
    `CHECK("T09a_exhaustive_131072_mismatch", 0, mism)
    `CHECK("T09b_all_classes_seen", 1'b1, (n_cls[C_OK] > 0 && n_cls[C_ZERO] > 0 && n_cls[C_OV] > 0 && n_cls[C_UF] > 0))

`ifdef DUMP_MODEL
    for (int i = 0; i < 256; i++) for (int j = 0; j < 256; j++) for (int k = 0; k < 2; k++) begin
      c = model(8'(i), 8'(j), 1'(k), er);
      if (c == C_OK) $display("M %h %h %0d ok %h", 8'(i), 8'(j), k, er);
      else           $display("M %h %h %0d %s", 8'(i), 8'(j), k, c == C_ZERO ? "zero" : c == C_OV ? "ov" : "uf");
    end
`endif
    `TB_DONE
  end
endmodule
