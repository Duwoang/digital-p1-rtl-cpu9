// proc: 9-bit CPU V3 with the integrated 9-bit FPU and the addf instruction (Lab 6).
// v1.1 timing fix: both FPU operands are registered (AF at T3, BF at T4) and GF is loaded at T5,
// so the FPU path starts at AF/BF instead of IR -> decoder -> bus mux; addf takes one extra step (T6).
module proc (
  input  logic [8:0] DIN,
  input  logic       Resetn,
  input  logic       Clock,
  input  logic       Run,
  output logic [8:0] DOUT,
  output logic [8:0] ADDR,
  output logic       W
);
  typedef enum logic [2:0] {T0 = 3'd0, T1 = 3'd1, T2 = 3'd2, T3 = 3'd3, T4 = 3'd4, T5 = 3'd5, T6 = 3'd6} state_t;
  state_t Tstep_Q, Tstep_D;

  localparam logic [2:0] OP_MV = 3'b000, OP_MVI = 3'b001, OP_ADD  = 3'b010, OP_SUB  = 3'b011,
                         OP_LD = 3'b100, OP_ST  = 3'b101, OP_MVNZ = 3'b110, OP_ADDF = 3'b111;

  logic [8:0] IR;
  logic [2:0] I;
  logic [7:0] Xreg, Yreg, Rin, Rout;
  logic       IRin, Ain, Gin, AFin, BFin, GFin, DINout, AddSub, AddSubF;
  logic [1:0] Gout;     // 10 = G (Addsub), 01 = GF (FPU)
  logic       incr_PC, ADDRin, DOUTin, W_D;
  logic [8:0] R [0:7];
  logic [8:0] A, G, Sum, AF, BF, GF, SumF, BusWires;

  assign I = IR[8:6];
  dec3to8 decX (.W(IR[5:3]), .En(1'b1), .Y(Xreg));
  dec3to8 decY (.W(IR[2:0]), .En(1'b1), .Y(Yreg));

  // Control FSM: next state
  always_comb begin
    Tstep_D = Tstep_Q;
    case (Tstep_Q)
      T0: Tstep_D = Run ? T1 : T0;
      T1: Tstep_D = T2;
      T2: Tstep_D = T3;
      T3: begin
        case (I)
          OP_MV, OP_MVNZ: Tstep_D = T0;
          OP_MVI, OP_ADD, OP_SUB, OP_LD, OP_ST, OP_ADDF: Tstep_D = T4;
          default: Tstep_D = T0;
        endcase
      end
      T4:      Tstep_D = T5;
      T5:      Tstep_D = (I == OP_ADDF) ? T6 : T0;
      T6:      Tstep_D = T0;
      default: Tstep_D = T0;
    endcase
  end

  // Control FSM: outputs
  always_comb begin
    {IRin, Ain, Gin, AFin, BFin, GFin, DINout, AddSub, AddSubF, incr_PC, ADDRin, DOUTin, W_D} = '0;
    Gout = 2'b00;
    Rin  = '0;
    Rout = '0;
    case (Tstep_Q)
      T0: begin
        if (Run) begin
          Rout    = 8'b1000_0000;
          ADDRin  = 1'b1;
          incr_PC = 1'b1;
        end
      end
      T1: ;
      T2: begin
        IRin = 1'b1;
      end
      T3: begin
        case (I)
          OP_MV: begin
            Rout = Yreg;
            Rin  = Xreg;
          end
          OP_MVNZ: begin
            if (G != 9'd0) begin
              Rout = Yreg;
              Rin  = Xreg;
            end
          end
          OP_MVI: begin
            Rout    = 8'b1000_0000;
            ADDRin  = 1'b1;
            incr_PC = 1'b1;
          end
          OP_ADD, OP_SUB: begin
            Rout = Xreg;
            Ain  = 1'b1;
          end
          OP_ADDF: begin
            Rout = Xreg;
            AFin = 1'b1;
          end
          OP_LD, OP_ST: begin
            Rout   = Yreg;
            ADDRin = 1'b1;
          end
          default: ;
        endcase
      end
      T4: begin
        case (I)
          OP_MVI, OP_LD: ;
          OP_ADD: begin
            Rout = Yreg;
            Gin  = 1'b1;
          end
          OP_SUB: begin
            Rout   = Yreg;
            AddSub = 1'b1;
            Gin    = 1'b1;
          end
          OP_ADDF: begin
            Rout = Yreg;
            BFin = 1'b1;
          end
          OP_ST: begin
            Rout   = Xreg;
            DOUTin = 1'b1;
            W_D    = 1'b1;
          end
          default: ;
        endcase
      end
      T5: begin
        case (I)
          OP_MVI, OP_LD: begin
            DINout = 1'b1;
            Rin    = Xreg;
          end
          OP_ADD, OP_SUB: begin
            Gout = 2'b10;
            Rin  = Xreg;
          end
          OP_ADDF: begin
            GFin = 1'b1;   // FPU inputs are now the registers AF and BF
          end
          OP_ST: ;
          default: ;
        endcase
      end
      T6: begin
        if (I == OP_ADDF) begin
          Gout = 2'b01;
          Rin  = Xreg;
        end
      end
      default: ;
    endcase
  end

  // Control FSM: state register & W flip-flop
  always_ff @(posedge Clock, negedge Resetn) begin
    if (!Resetn) begin
      Tstep_Q <= T0;
      W       <= 1'b0;
    end else begin
      Tstep_Q <= Tstep_D;
      W       <= W_D;
    end
  end

  // Datapath: R0..R6, R7 (PC), IR, A, G, AF, BF, GF, ADDR, DOUT
  genvar i;
  generate
    for (i = 0; i < 7; i++) begin : g_reg
      regn u_r (.R(BusWires), .Rin(Rin[i]), .Clock(Clock), .Q(R[i]));
    end
  endgenerate

  pc_count u_pc (
    .R       (BusWires),
    .Resetn  (Resetn),
    .Clock   (Clock),
    .R7in    (Rin[7]),
    .incr_PC (incr_PC),
    .Q       (R[7])
  );

  regn u_ir   (.R(DIN),      .Rin(IRin),   .Clock(Clock), .Q(IR));
  regn u_a    (.R(BusWires), .Rin(Ain),    .Clock(Clock), .Q(A));
  regn u_g    (.R(Sum),      .Rin(Gin),    .Clock(Clock), .Q(G));
  regn u_af   (.R(BusWires), .Rin(AFin),   .Clock(Clock), .Q(AF));
  regn u_bf   (.R(BusWires), .Rin(BFin),   .Clock(Clock), .Q(BF));
  regn u_gf   (.R(SumF),     .Rin(GFin),   .Clock(Clock), .Q(GF));
  regn u_addr (.R(BusWires), .Rin(ADDRin), .Clock(Clock), .Q(ADDR));
  regn u_dout (.R(BusWires), .Rin(DOUTin), .Clock(Clock), .Q(DOUT));

  // verilator lint_off UNUSEDSIGNAL
  logic fpu_z, fpu_ov;
  // verilator lint_on UNUSEDSIGNAL

  addsub9     u_as  (.A(A),  .B(BusWires), .AddSub(AddSub),  .Sum(Sum));
  fpu9_addsub u_fpu (.a(AF), .b(BF),       .s(AddSubF),      .result(SumF), .z(fpu_z), .ov(fpu_ov));

  // Bus multiplexer
  always_comb begin
    if (DINout)            BusWires = DIN;
    else if (Gout == 2'b10) BusWires = G;
    else if (Gout == 2'b01) BusWires = GF;
    else begin
      BusWires = 9'd0;
      for (int k = 0; k < 8; k++) begin
        if (Rout[k]) BusWires = R[k];
      end
    end
  end
endmodule
