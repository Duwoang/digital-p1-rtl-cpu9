// Exp2: FSM Moore 9 trang thai ma nhi phan 4 bit (Table 3 cua Lab: A=0000 ... H=0111, I=1000).
// Reset dong bo, tich cuc thap.
module fsm_binary (
  input  logic       clk,
  input  logic       resetn,
  input  logic       w,
  output logic [3:0] y,
  output logic       z
);
  typedef enum logic [3:0] {
    A = 4'b0000, B = 4'b0001, C = 4'b0010, D = 4'b0011, E = 4'b0100,
    F = 4'b0101, G = 4'b0110, H = 4'b0111, I = 4'b1000
  } state_t;

  state_t state, next;

  // Thanh ghi trang thai (reset dong bo, tich cuc thap)
  always_ff @(posedge clk) begin
    if (!resetn) state <= A;
    else         state <= next;
  end

  // Logic trang thai ke tiep
  always_comb begin
    next = state;
    case (state)
      A: next = w ? F : B;
      B: next = w ? F : C;
      C: next = w ? F : D;
      D: next = w ? F : E;
      E: next = w ? F : E;
      F: next = w ? G : B;
      G: next = w ? H : B;
      H: next = w ? I : B;
      I: next = w ? I : B;
      default: next = A;
    endcase
  end

  assign y = state;
  assign z = (state == E) || (state == I);
endmodule
