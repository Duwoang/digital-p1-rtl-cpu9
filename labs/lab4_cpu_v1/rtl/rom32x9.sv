// rom32x9 — ROM 32 x 9 có thanh ghi địa chỉ (Lab 4 Exp2, Figure 4; code gốc ở Pre-Lab 4 Exercise 3).
// Viết theo kiểu "thanh ghi địa chỉ + đọc tổ hợp": tương đương "đọc rồi chốt ngõ ra" của Pre-Lab
// (cả hai đều trễ đúng 1 cạnh MClock), nhưng khớp hình vẽ trong Lab 4 hơn.
//
// ASSUMPTION: Pre-Lab 4 ghi lẫn "32 four-bit words" và "32 x 9"; chọn 32 x 9 theo Lab 4 Figure 4.
// Nội dung: $readmemh(INIT_FILE). Với `make sim` (chạy từ gốc repo) đường dẫn tính từ gốc repo.
// Với Quartus: tạo .mif bằng scripts/asm9.py --mif ... --depth 32, hoặc đổi INIT_FILE cho đúng
// thư mục project Quartus (Quartus hỗ trợ $readmemh trong initial cho ROM suy diễn).
module rom32x9 #(
`ifdef VERILATOR
  parameter string INIT_FILE = "labs/lab4_cpu_v1/mem/prog_e2.hex"
`else
  parameter        INIT_FILE = "labs/lab4_cpu_v1/mem/prog_e2.hex"
`endif
) (
  input  logic       Clock,
  input  logic [4:0] ADDRESS,
  output logic [8:0] DATAOUT
);
  logic [8:0] rom [0:31];
  logic [4:0] addr_q;

  initial begin
    for (int i = 0; i < 32; i++) rom[i] = 9'h000;
    $readmemh(INIT_FILE, rom);
  end

  always_ff @(posedge Clock)
    addr_q <= ADDRESS;

  assign DATAOUT = rom[addr_q];
endmodule
