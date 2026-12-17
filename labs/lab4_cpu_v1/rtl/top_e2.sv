// top_e2 — processor + ROM 32x9 + counter 5 bit (Lab 4 Exp2, Figure 3).
module top_e2 #(
`ifdef VERILATOR
  parameter string INIT_FILE = "labs/lab4_cpu_v1/mem/prog_e2.hex"
`else
  parameter        INIT_FILE = "labs/lab4_cpu_v1/mem/prog_e2.hex"
`endif
) (
  input  logic       Resetn,
  input  logic       MClock,
  input  logic       PClock,
  input  logic       Run,
  output logic       Done,
  output logic [8:0] BusWires
);
  logic [4:0] addr;
  logic [8:0] rom_data;

  counter5 u_cnt (
    .Clock  (MClock),
    .Resetn (Resetn),
    .Q      (addr)
  );

  rom32x9 #(.INIT_FILE(INIT_FILE)) u_rom (
    .Clock   (MClock),
    .ADDRESS (addr),
    .DATAOUT (rom_data)
  );

  proc u_proc (
    .DIN      (rom_data),
    .Resetn   (Resetn),
    .Clock    (PClock),
    .Run      (Run),
    .Done     (Done),
    .BusWires (BusWires)
  );
endmodule
