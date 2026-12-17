// counter5 — bộ đếm 5 bit tăng theo cạnh lên MClock, Resetn tích cực thấp.
module counter5 (
  input  logic       Clock,
  input  logic       Resetn,
  output logic [4:0] Q
);
  always_ff @(posedge Clock, negedge Resetn) begin
    if (!Resetn) Q <= 5'd0;
    else         Q <= Q + 5'd1;
  end
endmodule
