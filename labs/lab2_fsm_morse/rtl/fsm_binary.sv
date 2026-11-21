// Exp2: cùng FSM với Exp1, mô tả bằng enum + always_ff (thanh ghi trạng thái) + always_comb (next state).
// Mã nhị phân 4 bit y3..y0 theo Table 3 của Lab (A=0000 ... H=0111, I=1000).
// Quartus: Assignments > Settings > Compiler Settings > Advanced Settings (Synthesis) >
//          State Machine Processing = User-Encoded (rồi thử One-Hot và so báo cáo State Machines).
// KHUNG: điền các case còn lại. Khung biên dịch được nhưng testbench sẽ FAIL cho tới khi điền đúng.
module fsm_binary (
  input  logic       clk,
  input  logic       resetn,   // reset ĐỒNG BỘ, tích cực thấp (theo Lab; Pre-Lab skeleton dùng async, xem README)
  input  logic       w,
  output logic [3:0] y,        // mã trạng thái hiện tại (nối LEDR nếu muốn quan sát)
  output logic       z
);
  typedef enum logic [3:0] {
    A = 4'b0000, B = 4'b0001, C = 4'b0010, D = 4'b0011, E = 4'b0100,
    F = 4'b0101, G = 4'b0110, H = 4'b0111, I = 4'b1000
  } state_t;

  state_t state, next;

  // thanh ghi trạng thái
  always_ff @(posedge clk) begin
    if (!resetn) state <= A;
    else         state <= next;
  end

  // next-state: gán mặc định trước khi vào case
  // Tự hỏi: nếu bỏ dòng mặc định "next = state" hoặc bỏ default thì nguy cơ gì (latch? trạng thái lạ)?
  always_comb begin
    next = state;
    case (state)
      A: if (w) next = F; else next = B;
      // TODO: B, C, D, E, F, G, H, I
      default: next = A;
    endcase
  end

  assign y = state;
  assign z = 1'b0;   // TODO: đầu ra Moore
endmodule
