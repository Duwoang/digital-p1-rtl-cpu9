// addsub9: 9-bit adder/subtractor for the CPU datapath (reused from Lab 4).
module addsub9 (
  input  logic [8:0] A,
  input  logic [8:0] B,
  input  logic       AddSub,
  output logic [8:0] Sum
);
  assign Sum = A + (B ^ {9{AddSub}}) + {8'd0, AddSub};
endmodule
