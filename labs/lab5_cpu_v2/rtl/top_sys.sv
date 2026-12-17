// top_sys — processor + RAM 128x9 + thanh ghi LED (Lab 5 Figure 2).
// Giải mã địa chỉ: A8A7 = 00 -> RAM (A6..A0); A8A7 = 01 -> thanh ghi LED.
module top_sys #(
`ifdef VERILATOR
  parameter string INIT_FILE = "labs/lab5_cpu_v2/mem/led_count.hex"
`else
  parameter        INIT_FILE = "labs/lab5_cpu_v2/mem/led_count.hex"
`endif
) (
  input  logic       Clock,
  input  logic       Resetn,
  input  logic       Run,
  output logic [8:0] LEDR
);
  logic       run_sync, W;
  logic [8:0] DIN, DOUT, ADDR;

  sync2 u_sync (
    .Clock  (Clock),
    .Resetn (Resetn),
    .d      (Run),
    .q      (run_sync)
  );

  proc u_proc (
    .DIN    (DIN),
    .Resetn (Resetn),
    .Clock  (Clock),
    .Run    (run_sync),
    .DOUT   (DOUT),
    .ADDR   (ADDR),
    .W      (W)
  );

  ram128x9 #(.INIT_FILE(INIT_FILE)) u_ram (
    .clock   (Clock),
    .address (ADDR[6:0]),
    .data    (DOUT),
    .wren    (W && (ADDR[8:7] == 2'b00)),
    .q       (DIN)
  );

  always_ff @(posedge Clock, negedge Resetn) begin
    if (!Resetn)                        LEDR <= 9'd0;
    else if (W && (ADDR[8:7] == 2'b01)) LEDR <= DOUT;
  end
endmodule
