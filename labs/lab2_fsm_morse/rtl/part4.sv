// Exp4: Morse encoder cho 8 chữ cái đầu (Figure 5 của đề: letter selection, counter độ dài, thanh ghi dịch,
// bộ đếm nửa giây, FSM). dot = 0 -> LEDR0, dash = 1 -> LEDR1 (theo Lab; Pre-Lab cũ ghi LEDR/LEDG).
// KHUNG: VẼ FSM TRƯỚC (Pre-Lab Ex5 yêu cầu sơ đồ FSM), rồi mới khai báo enum và điền.
// Phải chốt trong README (ASSUMPTION) trước khi code: điểm dừng khi size == 1, thời điểm cập nhật data/size.
module part4 #(
  parameter int HALF_SEC = 25_000_000   // số chu kỳ CLOCK_50 cho 0,5 s; sim đặt nhỏ (vd 4)
) (
  input  logic [2:0] SW,         // chọn chữ: 000=A ... 111=H
  input  logic [1:0] KEY,        // KEY1 = bắt đầu, KEY0 = reset BẤT ĐỒNG BỘ (tích cực thấp, theo Lab)
  input  logic       CLOCK_50,
  output logic [1:0] LEDR        // LEDR0 = dot, LEDR1 = dash
);
  logic       clk, resetn, start;
  logic [3:0] morse_code, data;
  logic [2:0] morse_length, size;
  logic       load_regs, shift_and_count, light_on, tick;

  assign clk    = CLOCK_50;
  assign resetn = KEY[0];
  assign start  = ~KEY[1];       // nút nhấn tích cực thấp; TODO: đồng bộ hóa / bắt cạnh nếu cần

  // TODO: FSM (state_t, thanh ghi trạng thái, next-state). Khai báo enum sau khi vẽ FSM.
  typedef enum logic [1:0] {IDLE} state_t;
  state_t state;

  // TODO: bảng chọn chữ (Pre-Lab Ex5): morse_code (dot=0, dash=1, gửi LSB trước) và morse_length theo SW
  always_comb begin
    morse_code   = 4'b0000;
    morse_length = 3'd0;
  end

  // TODO: thanh ghi dịch + counter độ dài: reset -> data = size = 0; load_regs -> nạp;
  //       shift_and_count -> dịch phải (data[2:0] <= data[3:1], data[3] <= 0) và size <= size - 1
  always_ff @(posedge clk or negedge resetn) begin
    if (!resetn) begin
      data <= '0;
      size <= '0;
    end else begin
      data <= data;
      size <= size;
    end
  end

  // TODO: bộ đếm thời gian (tick mỗi 0,5 s hoặc 1 s tùy cách bạn chia pha ON/OFF)
  modulo_counter #(.MAX(HALF_SEC)) u_cnt (.clk(clk), .resetn(resetn), .tick(tick));

  // TODO: đầu ra của FSM
  assign load_regs       = 1'b0;
  assign shift_and_count = 1'b0;
  assign light_on        = 1'b0;

  // TODO: LEDR0 khi light_on và bit đang gửi là dot, LEDR1 khi là dash
  assign LEDR = 2'b00;

  // tránh cảnh báo unused trên khung
  logic unused;
  assign unused = &{1'b0, start, state, morse_code, morse_length, data, size, tick,
                    load_regs, shift_and_count, light_on, SW};
endmodule
