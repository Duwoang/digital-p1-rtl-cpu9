// addsub9: 9-bit adder/subtractor for the CPU datapath (Lab 4, Figure 1).
// AddSub = 0: Sum = A + B ; AddSub = 1: Sum = A - B (two's complement, low 9 bits).
module addsub9 (
  input  logic [8:0] A,
  input  logic [8:0] B,
  input  logic       AddSub,
  output logic [8:0] Sum
);
  assign Sum = A + (B ^ {9{AddSub}}) + {8'd0, AddSub};
endmodule
