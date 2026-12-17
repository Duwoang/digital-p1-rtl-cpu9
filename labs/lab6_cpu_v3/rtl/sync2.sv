// sync2: 2-FF synchronizer for the asynchronous Run input (SW9).
module sync2 (
  input  logic Clock,
  input  logic Resetn,
  input  logic d,
  output logic q
);
  logic q1;

  always_ff @(posedge Clock, negedge Resetn) begin
    if (!Resetn) begin
      q1 <= 1'b0;
      q  <= 1'b0;
    end else begin
      q1 <= d;
      q  <= q1;
    end
  end
endmodule
