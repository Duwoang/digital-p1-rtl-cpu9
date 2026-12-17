// Wrapper per the Lab 2 Exp1 handout (DE10-Standard pin mapping): SW0 = resetn, SW1 = w, KEY0 = manual clk,
// LEDR8..LEDR0 = y8..y0, LEDR9 = z. Pin mapping only; simulation uses fsm_onehot directly.
// Note: DE10 KEYs are active-low (releasing the button gives a rising edge). Not run on a board (no kit).
/* verilator lint_off UNUSEDSIGNAL */
module part1 (
  input  logic [9:0] SW,
  input  logic [3:0] KEY,
  output logic [9:0] LEDR
);
/* verilator lint_on UNUSEDSIGNAL */
  logic [8:0] y;
  logic       z;

  fsm_onehot u_fsm (.clk(KEY[0]), .resetn(SW[0]), .w(SW[1]), .y(y), .z(z));

  assign LEDR[8:0] = y;
  assign LEDR[9]   = z;
endmodule
