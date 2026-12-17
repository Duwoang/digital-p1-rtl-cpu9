// rom32x9: 32 x 9 ROM with an address register (Lab 4 Exp2, Figure 4; original code in Pre-Lab 4 Exercise 3).
// Written as "address register + combinational read": equivalent to the Pre-Lab's "read then register the output"
// (both have exactly 1 MClock edge of latency), but closer to the Lab 4 figure.
//
// ASSUMPTION: Pre-Lab 4 mentions both "32 four-bit words" and "32 x 9"; 32 x 9 is used, following Lab 4 Figure 4.
// Content: $readmemh(INIT_FILE). With `make sim` (run from the repository root) the path is relative to the root.
// For Quartus: create a .mif with scripts/asm9.py --mif ... --depth 32, or point INIT_FILE to the
// Quartus project folder (Quartus supports $readmemh in initial for an inferred ROM).
module rom32x9 #(
`ifdef VERILATOR
  parameter string INIT_FILE = "labs/lab4_cpu_v1/mem/prog_e2.hex"
`else
  parameter        INIT_FILE = "labs/lab4_cpu_v1/mem/prog_e2.hex"
`endif
) (
  input  logic       Clock,
  input  logic [4:0] ADDRESS,
  output logic [8:0] DATAOUT
);
  logic [8:0] rom [0:31];
  logic [4:0] addr_q;

  initial begin
    for (int i = 0; i < 32; i++) rom[i] = 9'h000;
    $readmemh(INIT_FILE, rom);
  end

  always_ff @(posedge Clock)
    addr_q <= ADDRESS;

  assign DATAOUT = rom[addr_q];
endmodule
