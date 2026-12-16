// Exp4: Morse encoder cho 8 chu cai dau A..H.
// dot = 0 -> LEDR0, dash = 1 -> LEDR1, phat LSB truoc.
// KEY0 = reset bat dong bo (tich cuc thap), KEY1 = start (tich cuc thap, bat muc).
module part4 #(
  parameter int HALF_SEC = 25_000_000
) (
  input  logic [2:0] SW,         // chon chu: 000=A ... 111=H
  input  logic [1:0] KEY,        // KEY1 = start, KEY0 = async reset_n
  input  logic       CLOCK_50,
  output logic [1:0] LEDR        // LEDR0 = dot, LEDR1 = dash
);
  logic       clk, resetn, start;
  logic [3:0] morse_code, data;
  logic [2:0] morse_length, size;
  logic       load_regs, shift_and_count, light_on, tick;

  assign clk    = CLOCK_50;
  assign resetn = KEY[0];
  assign start  = ~KEY[1];

  typedef enum logic [1:0] {
    IDLE = 2'd0,
    WAIT = 2'd1,
    ON   = 2'd2,
    OFF  = 2'd3
  } state_t;

  state_t state, next;

  // Thanh ghi trang thai FSM (async reset theo KEY0)
  always_ff @(posedge clk or negedge resetn) begin
    if (!resetn) state <= IDLE;
    else         state <= next;
  end

  // Logic chuyen trang thai va dieu khien datapath
  always_comb begin
    next            = state;
    load_regs       = 1'b0;
    shift_and_count = 1'b0;
    light_on        = 1'b0;

    case (state)
      IDLE: begin
        if (start) begin
          load_regs = 1'b1;
          next      = WAIT;
        end
      end
      WAIT: begin
        if (tick) next = ON;
      end
      ON: begin
        light_on = 1'b1;
        if (tick) begin
          if (size <= 3'd1) begin
            next = IDLE;
          end else begin
            shift_and_count = 1'b1;
            next            = OFF;
          end
        end
      end
      OFF: begin
        if (tick) next = ON;
      end
      default: next = IDLE;
    endcase
  end

  // Bang chon chu (dot=0, dash=1, gui LSB truoc)
  always_comb begin
    case (SW)
      3'd0: begin morse_code = 4'b0010; morse_length = 3'd2; end // A: .-
      3'd1: begin morse_code = 4'b0001; morse_length = 3'd4; end // B: -...
      3'd2: begin morse_code = 4'b0101; morse_length = 3'd4; end // C: -.-.
      3'd3: begin morse_code = 4'b0001; morse_length = 3'd3; end // D: -..
      3'd4: begin morse_code = 4'b0000; morse_length = 3'd1; end // E: .
      3'd5: begin morse_code = 4'b0100; morse_length = 3'd4; end // F: ..-.
      3'd6: begin morse_code = 4'b0011; morse_length = 3'd3; end // G: --.
      3'd7: begin morse_code = 4'b0000; morse_length = 3'd4; end // H: ....
      default: begin morse_code = 4'b0000; morse_length = 3'd0; end
    endcase
  end

  // Thanh ghi dich va bo dem do dai con lai
  always_ff @(posedge clk or negedge resetn) begin
    if (!resetn) begin
      data <= 4'b0000;
      size <= 3'd0;
    end else if (load_regs) begin
      data <= morse_code;
      size <= morse_length;
    end else if (shift_and_count) begin
      data <= {1'b0, data[3:1]};
      size <= size - 3'd1;
    end
  end

  // Bo dem nua giay
  modulo_counter #(.MAX(HALF_SEC)) u_cnt (.clk(clk), .resetn(resetn), .tick(tick));

  // LEDR0 = dot (data[0]==0), LEDR1 = dash (data[0]==1) khi light_on
  assign LEDR[0] = light_on & ~data[0];
  assign LEDR[1] = light_on &  data[0];
endmodule
