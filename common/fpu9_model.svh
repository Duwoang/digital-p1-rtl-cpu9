// fpu9_model.svh — model tham chiếu cho FPU 9 bit của Lab 6, dùng chung bởi tb_fpu9 và tb_v3_proc.
// `include TRONG thân module TB, SAU khi khai báo các parameter chính sách:
//   GUARD (int), UF_FLUSH (bit), ZERO_CODE (logic [8:0]), E_MAX (int).
// Định dạng (Lab 6): [8] = S, [7:4] = E (bias 7), [3:0] = F; giá trị = (-1)^S * 1.F * 2^(E-7).
// Tổng quát hóa từ model của tb_fpu8 (Lab 3): tính bằng số nguyên trên định trị 5 bit, KHÔNG chép RTL.
//   - Chọn toán hạng có độ lớn {E, M} lớn hơn; dịch phải toán hạng nhỏ (GUARD bit giữ thêm).
//   - Cùng dấu thì cộng, khác dấu thì trừ độ lớn; chuẩn hóa; cắt (truncate) phần lẻ.
//   - Kết quả 0 -> C_ZERO; mũ > E_MAX -> C_OV; mũ < 0 -> C_UF.
// CHÍNH SÁCH LÀ ASSUMPTION (đề Lab 6 không quy định): phải khớp RTL và ghi trong README Lab 6.

  typedef enum logic [1:0] {C_OK, C_ZERO, C_OV, C_UF} cls_t;

  function automatic cls_t fpu9_model(input logic [8:0] x, input logic [8:0] y, input logic sub,
                                      output logic [8:0] r);
    int sx, ex, mx, sy, ey, my;
    int sb, eb, mb, ss, es, ms, d;
    longint big, sml, sum;
    int p, e_out, f_out;
    sx = int'(x[8]); ex = int'(x[7:4]); mx = 16 + int'(x[3:0]);
    sy = int'(y[8]) ^ int'(sub); ey = int'(y[7:4]); my = 16 + int'(y[3:0]);
    if (ex > ey || (ex == ey && mx >= my)) begin
      sb = sx; eb = ex; mb = mx; ss = sy; es = ey; ms = my;
    end else begin
      sb = sy; eb = ey; mb = my; ss = sx; es = ex; ms = mx;
    end
    d   = eb - es;
    big = longint'(mb) << GUARD;
    sml = (longint'(ms) << GUARD) >> d;
    sum = (sb == ss) ? big + sml : big - sml;
    r   = '0;
    if (sum == 0) return C_ZERO;
    p = 0;
    for (int i = 0; i < 64; i++) if (sum[i]) p = i;
    e_out = eb + (p - (4 + GUARD));
    f_out = (p >= 4) ? int'((sum >> (p - 4)) & 15) : int'((sum << (4 - p)) & 15);
    if (e_out > E_MAX) return C_OV;
    if (e_out < 0) return C_UF;
    r = {1'(sb), 4'(e_out), 4'(f_out)};
    return C_OK;
  endfunction

  // Giá trị CPU sẽ ghi vào Rx cho addf (không có cờ z/ov đi ra ngoài CPU).
  // Nếu CHECK_OV_CPU = 1 thì tràn trên trả về OV_CODE (9'h000) và kiểm như giá trị hợp lệ.
  function automatic bit fpu9_cpu_result(input logic [8:0] x, input logic [8:0] y, output logic [8:0] r);
    cls_t c;
    c = fpu9_model(x, y, 1'b0, r);
    case (c)
      C_OK:    return 1'b1;
      C_ZERO:  begin r = ZERO_CODE; return 1'b1; end
      C_UF:    begin r = ZERO_CODE; return UF_FLUSH; end
      default: begin r = OV_CODE;   return CHECK_OV_CPU; end
    endcase
  endfunction
