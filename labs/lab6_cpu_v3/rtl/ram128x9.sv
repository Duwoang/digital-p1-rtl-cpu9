// ram128x9 — model RAM đồng bộ 128 x 9, MỘT port, ngõ ra KHÔNG registered.
// Hành vi giống IP "RAM: 1-PORT" của Quartus với cấu hình Lab 5 yêu cầu: address/data/wren được chốt ở
// cạnh lên clock; q = mem[địa chỉ đã chốt] (đọc tổ hợp sau thanh ghi địa chỉ). Ghi rồi đọc cùng địa chỉ
// ở chu kỳ sau thấy dữ liệu mới.
//
// Dùng cho mô phỏng Verilator. Trên Quartus, đề yêu cầu tạo RAM bằng IP Catalog (1-PORT, 9 bit x 128,
// bỏ chọn "q output port" registered) với file .mif; khi đó bỏ file này khỏi project Quartus và đặt IP
// cùng tên port. Ghi chú sự thay thế này trong README (ASSUMPTION A4).
module ram128x9 #(
`ifdef VERILATOR
  parameter string INIT_FILE = ""
`else
  parameter        INIT_FILE = ""
`endif
) (
  input  logic       clock,
  input  logic [6:0] address,
  input  logic [8:0] data,
  input  logic       wren,
  output logic [8:0] q
);
  logic [8:0] mem [0:127];
  logic [6:0] addr_q;

  initial begin
    for (int i = 0; i < 128; i++) mem[i] = 9'h000;
    if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
  end

  always_ff @(posedge clock) begin
    if (wren) mem[address] <= data;
    addr_q <= address;
  end

  assign q = mem[addr_q];
endmodule
