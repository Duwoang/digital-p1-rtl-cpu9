// proc — CPU 9-bit V1, Simple Processor (Lab 4 Exp1: mv, mvi, add, sub).
module proc (
  input  logic [8:0] DIN,
  input  logic       Resetn,
  input  logic       Clock,
  input  logic       Run,
  output logic       Done,
  output logic [8:0] BusWires
);
  typedef enum logic [1:0] {T0 = 2'b00, T1 = 2'b01, T2 = 2'b10, T3 = 2'b11} state_t;
  state_t Tstep_Q, Tstep_D;

  localparam logic [2:0] OP_MV = 3'b000, OP_MVI = 3'b001, OP_ADD = 3'b010, OP_SUB = 3'b011;

  logic [8:0] IR;                       // IIIXXXYYY
  logic [2:0] I;
  logic [7:0] Xreg, Yreg;
  logic [7:0] Rin, Rout;
  logic       IRin, Ain, Gin, Gout, DINout, AddSub;
  logic [8:0] R [0:7];
  logic [8:0] A, G, Sum;

  assign I = IR[8:6];
  dec3to8 decX (.W(IR[5:3]), .En(1'b1), .Y(Xreg));
  dec3to8 decY (.W(IR[2:0]), .En(1'b1), .Y(Yreg));

  // Control FSM: next state
  always_comb begin
    Tstep_D = Tstep_Q;
    case (Tstep_Q)
      T0: if (Run) Tstep_D = T1; else Tstep_D = T0;
      T1: begin
        case (I)
          OP_MV, OP_MVI:   Tstep_D = T0;
          OP_ADD, OP_SUB:  Tstep_D = T2;
          default:         Tstep_D = T0;
        endcase
      end
      T2:      Tstep_D = T3;
      T3:      Tstep_D = T0;
      default: Tstep_D = T0;
    endcase
  end

  // Control FSM: outputs
  always_comb begin
    {IRin, Ain, Gin, Gout, DINout, AddSub, Done} = '0;
    Rin  = '0;
    Rout = '0;
    case (Tstep_Q)
      T0: begin
        IRin = 1'b1;
      end
      T1: begin
        case (I)
          OP_MV: begin
            Rout = Yreg;
            Rin  = Xreg;
            Done = 1'b1;
          end
          OP_MVI: begin
            DINout = 1'b1;
            Rin    = Xreg;
            Done   = 1'b1;
          end
          OP_ADD, OP_SUB: begin
            Rout = Xreg;
            Ain  = 1'b1;
          end
          default: Done = 1'b1;  // unused opcode (100..111): treated as NOP, Done asserted right in T1
        endcase
      end
      T2: begin
        case (I)
          OP_ADD: begin
            Rout = Yreg;
            Gin  = 1'b1;
          end
          OP_SUB: begin
            Rout   = Yreg;
            AddSub = 1'b1;
            Gin    = 1'b1;
          end
          default: ;
        endcase
      end
      T3: begin
        case (I)
          OP_ADD, OP_SUB: begin
            Gout = 1'b1;
            Rin  = Xreg;
            Done = 1'b1;
          end
          default: ;
        endcase
      end
      default: ;
    endcase
  end

  // Control FSM: state register
  always_ff @(posedge Clock, negedge Resetn) begin
    if (!Resetn) Tstep_Q <= T0;
    else         Tstep_Q <= Tstep_D;
  end

  // Datapath: R0..R7, IR, A, G, AddSub, BusMux
  genvar i;
  generate
    for (i = 0; i < 8; i++) begin : g_reg
      regn u_r (.R(BusWires), .Rin(Rin[i]), .Clock(Clock), .Q(R[i]));
    end
  endgenerate

  regn u_ir (.R(DIN),      .Rin(IRin), .Clock(Clock), .Q(IR));
  regn u_a  (.R(BusWires), .Rin(Ain),  .Clock(Clock), .Q(A));
  regn u_g  (.R(Sum),      .Rin(Gin),  .Clock(Clock), .Q(G));

  addsub9 u_as (.A(A), .B(BusWires), .AddSub(AddSub), .Sum(Sum));

  always_comb begin
    if (DINout)      BusWires = DIN;
    else if (Gout)   BusWires = G;
    else begin
      BusWires = 9'd0;
      for (int k = 0; k < 8; k++) begin
        if (Rout[k]) BusWires = R[k];
      end
    end
  end
endmodule
