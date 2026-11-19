// check.svh — macro kiểm tra dùng chung cho mọi testbench (P1 → P5, M1).
// Quy ước đầu ra (scripts/regress.sh và M1 sau này dựa vào đây):
//   mỗi phép kiểm  -> "PASS <tên>"  hoặc  "FAIL <tên> exp=.. got=.. @<time>"
//   kết thúc TB    -> "ALL PASS" (rồi $finish)  hoặc  $fatal(1, "<n> FAIL")
// Yêu cầu: TB khai báo `int errors = 0;` ở scope module và gọi `TB_DONE` ở cuối.
// Lưu ý: CHECK dùng được như một câu lệnh độc lập; đừng đặt ngay sau `if (...)` không có begin/end.
// Dùng === để X/Z bị coi là sai (tránh false pass).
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
