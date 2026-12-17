// ram128x9: synchronous 128 x 9 RAM model, SINGLE port, output NOT registered.
// Behaves like the Quartus "RAM: 1-PORT" IP configured as Lab 5 requires: address/data/wren are latched on the
// rising clock edge; q = mem[latched address] (combinational read after the address register). A read of the same
// address in the cycle after a write returns the new data.
//
// Used for both Verilator and Quartus. The handout asks for the RAM to be generated with the IP Catalog (1-PORT, 9 bits x 128,
// "q output port" not registered) with a .mif file; to do that, remove this file from the Quartus project and give the IP
// the same port names. This substitution is documented in the README (ASSUMPTION A4).
module ram128x9 #(
`ifdef VERILATOR
  parameter string INIT_FILE = ""
`else
  parameter        INIT_FILE = ""
`endif
) (
  input  logic       clock,
  input  logic [6:0] address,
  input  logic [8:0] data,
  input  logic       wren,
  output logic [8:0] q
);
  logic [8:0] mem [0:127];
  logic [6:0] addr_q;

  initial begin
    for (int i = 0; i < 128; i++) mem[i] = 9'h000;
    if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
  end

  always_ff @(posedge clock) begin
    if (wren) mem[address] <= data;
    addr_q <= address;
  end

  assign q = mem[addr_q];
endmodule
