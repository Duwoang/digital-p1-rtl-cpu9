// check.svh: shared check macros for every testbench (P1 → P5, M1).
// Output convention (scripts/regress.sh, and later M1, rely on it):
//   each check     -> "PASS <name>"  or  "FAIL <name> exp=.. got=.. @<time>"
//   end of the TB  -> "ALL PASS" (then $finish)  or  $fatal(1, "<n> FAIL")
// Requirement: the TB declares `int errors = 0;` at module scope and calls `TB_DONE` at the end.
// Note: CHECK is a standalone statement; do not put it right after an `if (...)` without begin/end.
// Uses === so that X/Z count as a mismatch (avoids false passes).
`ifndef CHECK_SVH
`define CHECK_SVH

`define CHECK(NAME, EXP, GOT) \
  begin \
    if ((EXP) !== (GOT)) begin \
      $display("FAIL %s exp=%0h got=%0h @%0t", NAME, EXP, GOT, $time); \
      errors++; \
    end else begin \
      $display("PASS %s", NAME); \
    end \
  end

`define TB_DONE \
  begin \
    if (errors == 0) begin \
      $display("ALL PASS"); \
      $finish; \
    end else begin \
      $fatal(1, "%0d FAIL", errors); \
    end \
  end

`endif
