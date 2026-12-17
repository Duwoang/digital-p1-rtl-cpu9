`timescale 1ns/1ps
`include "check.svh"
`include "cpu9_isa.svh"

// Lab 4 Exp2: checks top_e2 = proc + counter5 + rom32x9, with two clocks MClock / PClock as in Figure 3.
//
// The TB plays the person pressing buttons on the board (ASSUMPTION A3 in the README):
//   1. Reset: Resetn = 0, one MClock pulse and one PClock pulse (so a synchronous reset also takes effect), release Resetn.
//   2. Each program word: 1 MClock pulse -> the counter increments, the ROM address register latches -> DIN = next word.
//      After k MClock pulses since reset, DIN = rom[k-1].
//   3. Instruction: Run = 1, 1 PClock pulse (IR <- DIN), Run = 0. mvi: one more MClock pulse to put the immediate on DIN.
//      Then PClock pulses until Done = 1, plus one more PClock pulse so the FSM returns to T0.
// Expected values: the TB reads the SAME .hex file as the ROM and runs a small instruction-set simulator (ISS) below.
// Registers that were never loaded are not value-checked (INFO is printed); only the cycle count is checked.
// The program stops at word 9'h1FF (= addf R7,R7, not part of V1) or after 32 words.
module tb_e2_system;
  import cpu9_isa::*;

  parameter string INIT_FILE = "labs/lab4_cpu_v1/mem/prog_e2.hex";

  logic       Resetn = 1'b0;
  logic       MClock = 1'b0;
  logic       PClock = 1'b0;
  logic       Run    = 1'b0;
  logic       Done;
  logic [8:0] BusWires;
  int         errors = 0;

  top_e2 #(.INIT_FILE(INIT_FILE)) dut (
    .Resetn(Resetn), .MClock(MClock), .PClock(PClock), .Run(Run), .Done(Done), .BusWires(BusWires)
  );

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_e2_system);
  end
`endif

  initial begin
    #200000;
    $fatal(1, "TIMEOUT");
  end

  task automatic mpulse();
    #5 MClock = 1'b1;
    #5 MClock = 1'b0;
  endtask

  task automatic ppulse();
    #5 PClock = 1'b1;
    #5 PClock = 1'b0;
  endtask

  logic [8:0] prog [0:31];
  logic [8:0] val  [0:7];
  bit         vld  [0:7];
  int         pc, n_instr, n_checked;

  initial begin
    foreach (prog[i]) prog[i] = 9'h1FF;
    $readmemh(INIT_FILE, prog);
    foreach (vld[i]) vld[i] = 1'b0;

    // ---- reset ----
    #2;
    mpulse();
    ppulse();
    `CHECK("E2_reset_done_low", 1'b0, Done)
    Resetn = 1'b1;

    pc = 0; n_instr = 0; n_checked = 0;
    while (pc < 32 && prog[pc] !== 9'h1FF) begin
      logic [8:0] w, imm, exp;
      logic [2:0] op;
      int rx, ry, steps, exp_steps;
      bit ok;
      string name, mn;
      w  = prog[pc];
      op = w[8:6]; rx = int'(w[5:3]); ry = int'(w[2:0]);
      if (op > OP_SUB) begin
        $display("FAIL E2_pc%0d_opcode_%b_not_in_V1", pc, op);
        errors++;
        break;
      end

      mpulse();                       // DIN = prog[pc]
      Run = 1'b1;
      ppulse();                       // T0 -> T1, IR <- DIN
      Run = 1'b0;
      pc++;
      imm = '0;
      if (op == OP_MVI) begin
        mpulse();                     // DIN = immediate
        imm = prog[pc];
        pc++;
      end

      steps = 1;
      while (Done !== 1'b1 && steps < 6) begin
        ppulse();
        steps++;
      end

      // ISS: expected value of Rx
      case (op)
        OP_MV:   begin exp = val[ry];           ok = vld[ry];            end
        OP_MVI:  begin exp = imm;               ok = 1'b1;               end
        OP_ADD:  begin exp = val[rx] + val[ry]; ok = vld[rx] && vld[ry]; end
        default: begin exp = val[rx] - val[ry]; ok = vld[rx] && vld[ry]; end
      endcase
      exp_steps = (op == OP_ADD || op == OP_SUB) ? 3 : 1;
      case (op)
        OP_MV:   mn = "mv";
        OP_MVI:  mn = "mvi";
        OP_ADD:  mn = "add";
        default: mn = "sub";
      endcase
      name = $sformatf("E2_i%0d_%s_R%0d_R%0d", n_instr, mn, rx, ry);
      `CHECK({name, "_steps"}, exp_steps, steps)
      if (ok) begin
        `CHECK({name, "_bus"}, exp, BusWires)
        n_checked++;
      end else begin
        $display("INFO %s: reads a register that was never loaded, value not checked", name);
      end
      val[rx] = exp;
      vld[rx] = ok;
      n_instr++;

      ppulse();                       // back to T0
    end

    $display("INFO executed %0d instructions, value-checked %0d", n_instr, n_checked);
    `CHECK("E2_program_not_empty", 1'b1, n_instr > 0)
    `CHECK("E2_values_checked", 1'b1, n_checked > 0)
    `TB_DONE
  end
endmodule
