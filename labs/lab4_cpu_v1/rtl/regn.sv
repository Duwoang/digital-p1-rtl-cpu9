// regn — thanh ghi n bit có enable (code cho sẵn trong đề Lab 4, đã sửa cú pháp: ',' giữa các port,
// bỏ khai báo `reg` trùng, always_ff viết thường). Không có reset: nội dung sau reset là không xác định,
// đúng như đề. Chương trình phải nạp giá trị (mvi) trước khi đọc một thanh ghi.
module regn #(
  parameter int n = 9
) (
  input  logic [n-1:0] R,
  input  logic         Rin,
  input  logic         Clock,
  output logic [n-1:0] Q
);
  always_ff @(posedge Clock)
    if (Rin) Q <= R;
endmodule
