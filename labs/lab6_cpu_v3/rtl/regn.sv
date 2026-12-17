// regn: n-bit register with enable (code given in the Lab 4 handout, syntax fixed: ',' between ports,
// duplicate `reg` declaration removed, lowercase always_ff). No reset: the content after reset is undefined,
// exactly as in the handout. A program must load a value (mvi) before reading a register.
module regn #(
  parameter int n = 9
) (
  input  logic [n-1:0] R,
  input  logic         Rin,
  input  logic         Clock,
  output logic [n-1:0] Q
);
  always_ff @(posedge Clock)
    if (Rin) Q <= R;
endmodule
