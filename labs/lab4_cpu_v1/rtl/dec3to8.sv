// dec3to8 — giải mã 3 -> 8 có enable: Y[i] = 1 khi W = i (Y[0] ứng với R0).
// Đề Lab 4 cho code dùng `output [0:7] Y` với hằng 8'b10000000 cho W = 000. Ở đây đổi sang [7:0]
// (Verilator cảnh báo ASCRANGE với [0:7]); Ý NGHĨA CHỈ SỐ GIỮ NGUYÊN: Y[i] vẫn là Ri. Hằng số vì vậy
// viết ngược lại (W = 000 -> 8'b00000001). Đã sửa thêm cú pháp port / bỏ `reg Y` của code gốc.
module dec3to8 (
  input  logic [2:0] W,
  input  logic       En,
  output logic [7:0] Y
);
  always_comb begin
    if (En) begin
      case (W)
        3'b000:  Y = 8'b00000001;
        3'b001:  Y = 8'b00000010;
        3'b010:  Y = 8'b00000100;
        3'b011:  Y = 8'b00001000;
        3'b100:  Y = 8'b00010000;
        3'b101:  Y = 8'b00100000;
        3'b110:  Y = 8'b01000000;
        default: Y = 8'b10000000;
      endcase
    end else begin
      Y = 8'b00000000;
    end
  end
endmodule
