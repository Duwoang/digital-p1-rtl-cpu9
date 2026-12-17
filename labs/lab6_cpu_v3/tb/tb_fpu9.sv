`timescale 1ns/1ps
`include "check.svh"

// Lab 6: checks fpu9_addsub (9-bit FPU: [8] = S, [7:4] = E bias 7, [3:0] = F), combinational.
// Same structure as tb_fpu8 (Lab 3):
//   T01..T08: HAND-CALCULATED vectors (converted from the Lab 3 table to the 9-bit format, see the Lab 6 README).
//   T09: exhaustive 512 x 512 x 2 = 524 288 combinations against the model in common/fpu9_model.svh.
// The policy is parameterized (ASSUMPTION, must match the RTL): change it with -G or here; do NOT edit the model to PASS.
module tb_fpu9;
  parameter int         GUARD     = 0;
  parameter bit         UF_FLUSH  = 1;
  parameter logic [8:0] ZERO_CODE    = 9'h000;
  parameter logic [8:0] OV_CODE      = 9'h000;
  parameter bit         CHECK_OV_CPU = 1;
  parameter int         E_MAX        = 14;     // largest exponent of a valid result (Lab 3: 6 with a 3-bit E)

  logic [8:0] a = '0, b = '0;
  logic       s = 1'b0;
  logic [8:0] result;
  logic       z, ov;
  int         errors = 0;

  fpu9_addsub dut (.a(a), .b(b), .s(s), .result(result), .z(z), .ov(ov));

`include "fpu9_model.svh"

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_fpu9);
  end
`endif

  initial begin
    #10000000;
    $fatal(1, "TIMEOUT");
  end

  function automatic bit match(input cls_t c, input logic [8:0] r);
    case (c)
      C_OK:   return (result === r) && (z === 1'b0) && (ov === 1'b0);
      C_ZERO: return (result === ZERO_CODE) && (z === 1'b1) && (ov === 1'b0);
      C_OV:   return (ov === 1'b1);
      default:
        return UF_FLUSH ? ((result === ZERO_CODE) && (z === 1'b1) && (ov === 1'b0))
                        : (ov === 1'b0);
    endcase
  endfunction

  task automatic hand(input string name, input logic [8:0] av, input logic [8:0] bv, input logic sv,
                      input logic [8:0] er, input logic ez, input logic eov, input bit check_r = 1);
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
  logic [8:0] er;
  cls_t c;

  initial begin
    // 1.0 = 070, 2.0 = 080, 1.5 = 078, 0.75 = 068, -0.75 = 168, -3.375 = 18B, -2.625 = 185,
    // 8.0 = 0A0, 1.0625 = 071, 9.0 = 0A2, 248 (largest, E = 14) = 0EF
    hand("T01_add_1_1_eq_2",          9'h070, 9'h070, 1'b0, 9'h080, 1'b0, 1'b0);
    hand("T02_sub_1_1_zero",          9'h070, 9'h070, 1'b1, ZERO_CODE, 1'b1, 1'b0);
    hand("T03_add_0.75_neg0.75_zero", 9'h068, 9'h168, 1'b0, ZERO_CODE, 1'b1, 1'b0);
    hand("T04_add_neg3.375_0.75",     9'h18B, 9'h068, 1'b0, 9'h185, 1'b0, 1'b0);
    hand("T05_sub_0.75_neg0.75",      9'h068, 9'h168, 1'b1, 9'h078, 1'b0, 1'b0);
    hand("T06_add_248_248_ov",        9'h0EF, 9'h0EF, 1'b0, 9'h000, 1'b0, 1'b1, 0);
    hand("T07_add_8_1.0625_trunc",    9'h0A0, 9'h071, 1'b0, 9'h0A2, 1'b0, 1'b0);
    // 8 - 1.0625 = 6.9375; GUARD = 0 gives 7.0 (09C), keeping all bits gives 6.75 (09B)
    hand("T08_sub_8_1.0625_guard",    9'h0A0, 9'h071, 1'b1, (GUARD == 0) ? 9'h09C : 9'h09B, 1'b0, 1'b0);

    mism = 0; shown = 0;
    foreach (n_cls[i]) n_cls[i] = 0;
    for (int i = 0; i < 512; i++)
      for (int j = 0; j < 512; j++)
        for (int k = 0; k < 2; k++) begin
          a = 9'(i); b = 9'(j); s = 1'(k); #1;
          c = fpu9_model(a, b, s, er);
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
    $display("INFO exhaustive (GUARD=%0d, UF_FLUSH=%0d, E_MAX=%0d): ok=%0d zero=%0d ov=%0d uf=%0d mismatch=%0d",
             GUARD, UF_FLUSH, E_MAX, n_cls[C_OK], n_cls[C_ZERO], n_cls[C_OV], n_cls[C_UF], mism);
    `CHECK("T09a_exhaustive_524288_mismatch", 0, mism)
    `CHECK("T09b_all_classes_seen", 1'b1, (n_cls[C_OK] > 0 && n_cls[C_ZERO] > 0 && n_cls[C_OV] > 0 && n_cls[C_UF] > 0))
    `TB_DONE
  end
endmodule
