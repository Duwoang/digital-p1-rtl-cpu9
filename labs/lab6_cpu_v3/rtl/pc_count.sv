// pc_count — R7 (Program Counter) 9 bit: reset về 0, nạp song song (R7in), hoặc tăng 1 (incr_PC).
// Ưu tiên R7in trước incr_PC.
module pc_count (
  input  logic [8:0] R,
  input  logic       Resetn,
  input  logic       Clock,
  input  logic       R7in,
  input  logic       incr_PC,
  output logic [8:0] Q
);
  always_ff @(posedge Clock, negedge Resetn) begin
    if (!Resetn)      Q <= 9'd0;
    else if (R7in)    Q <= R;
    else if (incr_PC) Q <= Q + 9'd1;
  end
endmodule
