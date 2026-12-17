// dec3to8: 3 -> 8 decoder with enable: Y[i] = 1 when W = i (Y[0] corresponds to R0).
// The Lab 4 handout code uses `output [0:7] Y` with the constant 8'b10000000 for W = 000. Here it is changed to [7:0]
// (Verilator warns ASCRANGE on [0:7]); THE INDEX MEANING IS UNCHANGED: Y[i] is still Ri. The constants are therefore
// written reversed (W = 000 -> 8'b00000001). The port syntax was also fixed and the original `reg Y` removed.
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
