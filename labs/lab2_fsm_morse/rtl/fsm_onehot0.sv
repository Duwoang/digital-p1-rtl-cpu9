// Exp1 bước 5, Table 2: one-hot sửa đổi, reset về TOÀN 0 (A = 000000000).
// y0 = 1 ở mọi trạng thái khác A ("đã rời A"), nên A nhận ra bằng ~y0.
// So với Table 1 chỉ đổi 3 phương trình: y0+, y1+, y5+ (xem docs/equations.md).

module fsm_onehot0 (
  input  logic       clk,
  input  logic       resetn,   // reset ĐỒNG BỘ, tích cực thấp (SW0 trên board)
  input  logic       w,        // dữ liệu vào (SW1)
  output logic [8:0] y,        // trạng thái hiện tại theo Table 2
  output logic       z         // LEDR9
);
  logic [8:0] d;               // đầu vào D của từng flip-flop = trạng thái kế tiếp

  assign d[0] = resetn;                                              // mọi trạng thái kế tiếp (trừ reset) có y0 = 1
  assign d[1] = resetn & ~w & (~y[0] | y[5] | y[6] | y[7] | y[8]);   
  assign d[2] = resetn & ~w & y[1];                                  
  assign d[3] = resetn & ~w & y[2];                                  
  assign d[4] = resetn & ~w & (y[3] | y[4]);                         
  assign d[5] = resetn &  w & (~y[0] | y[1] | y[2] | y[3] | y[4]);   
  assign d[6] = resetn &  w & y[5];                                  
  assign d[7] = resetn &  w & y[6];                                  
  assign d[8] = resetn &  w & (y[7] | y[8]);                        

  genvar i;
  generate
    for (i = 0; i < 9; i++) begin : g_ff
      dff_r u_ff (.clk(clk), .d(d[i]), .q(y[i]));
    end
  endgenerate

  assign z = y[4] | y[8];      
endmodule
