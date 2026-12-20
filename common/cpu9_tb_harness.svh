// cpu9_tb_harness.svh: shared part of tb_v2_proc (Lab 5) and tb_v3_proc (Lab 6).
// `include it INSIDE the TB module body, after `int errors = 0;` and after `import cpu9_isa::*;`.
//
// Memory timing model (matches the synchronous ram128x9):
//   - If ADDRin is asserted in cycle k-1, the ADDR register holds the new value from cycle k;
//     the rising edge ending cycle k latches `addr_q <= ADDR` into the RAM → `DIN = mem[addr_q]`
//     is stable in cycle k+1, so the CPU latches it at the rising edge ending k+1 (T2: IRin, T5: mvi/ld).
//   - When `W === 1'b1`, the rising edge writes `mem[ADDR] <= DOUT`.
//   - Address `HALT_ADDR = 9'h1FF` marks the end of a program (`run_prog`).
//     Any write outside `[wr_lo..wr_hi]` and other than `HALT_ADDR` is reported as FAIL (`unexpected_write`).
//
// Latency table (cycles, from T0 to the edge ending the last step):
//   LAT_FETCH = 3 (T0..T2: ADDRin, wait for RAM, IRin)
//   LAT_SHORT = 1 (T3: mv, mvnz, opcode 111 NOP in V2) -> 4 cycles in total
//   LAT_LONG  = 3 (T3..T5: mvi, add, sub, ld, st) -> 6 cycles in total
//   LAT_ADDF  = 4 (T3..T6: addf in V3, operands registered in AF/BF before the FPU) -> 7 cycles in total

  logic       Clock  = 1'b0;
  logic       Resetn = 1'b0;
  logic       Run    = 1'b0;
  logic [8:0] DIN, DOUT, ADDR;
  logic       W;

  always #5 Clock = ~Clock;

  localparam logic [8:0] HALT_ADDR = 9'h1FF;
  localparam int         LAT_FETCH = 3;
  localparam int         LAT_SHORT = 1;
  localparam int         LAT_LONG  = 3;
  localparam int         LAT_ADDF  = 4;

  logic [8:0] mem      [0:511];
  logic [8:0] init_mem [0:511];
  logic [8:0] addr_q = '0;
  bit         halted;
  int         wr_lo, wr_hi, bad_writes, n_writes;
  int         last_cycles, clean_cycles;

  // Instruction coverage counters from the ISS (coverage group)
  int cov_op [8];
  int cov_rx_r7 = 0, cov_rx_eq_ry = 0, cov_mvnz_taken = 0, cov_mvnz_not = 0;

  always @(posedge Clock) begin
    if (Resetn === 1'b1 && W === 1'b1) begin
      n_writes++;
      if (ADDR == HALT_ADDR) begin
      end else if (int'(ADDR) < wr_lo || int'(ADDR) > wr_hi) begin
        bad_writes++;
        if (bad_writes <= 5)
          $display("FAIL unexpected_write addr=%h data=%h (allowed %h..%h) @%0t", ADDR, DOUT, wr_lo, wr_hi, $time);
      end
      mem[ADDR] <= DOUT;
    end
    addr_q <= ADDR;
  end

  assign DIN = mem[addr_q];

  // ---------------- small assembler ----------------
  int ap;

  task automatic asm_clear();
    foreach (mem[i]) mem[i] = 9'h000;
    ap = 0;
  endtask

  task automatic I(input logic [2:0] op, input int rx, input int ry);
    mem[ap] = enc(op, rx, ry);
    ap++;
  endtask

  task automatic MVI(input int rx, input logic [8:0] imm);
    mem[ap]     = enc(OP_MVI, rx, 0);
    mem[ap + 1] = imm;
    ap += 2;
  endtask

  task automatic HALT(input int r);
    MVI(r, 9'h1FF);
    I(OP_ST, r, r);
  endtask

  // ---------------- independent ISS for V2/V3 ----------------
  // Executes each instruction on a copy of init_mem and compares all 512 words + the total cycle count.
  task automatic iss_check(input string name, input int dut_cycles, input bit has_fpu = 1'b0);
    logic [8:0] imem [0:511];
    logic [8:0] ir_r [0:7];
    logic [8:0] g_reg, ir_w, imm_w, f_res;
    logic [2:0] op;
    int rx, ry, iss_cyc, steps, mism;
    bit iss_halt;

    for (int i = 0; i < 512; i++) imem[i] = init_mem[i];
    for (int i = 0; i < 8; i++)   ir_r[i] = 9'd0;
    g_reg = 9'd0;
    iss_cyc = 0;
    steps = 0;
    iss_halt = 1'b0;

    while (!iss_halt && steps < 2000) begin
      ir_w = imem[ir_r[7]];
      ir_r[7] = 9'(ir_r[7] + 9'd1);
      iss_cyc += LAT_FETCH;   // fetch T0..T2
      op = ir_w[8:6];
      rx = int'(ir_w[5:3]);
      ry = int'(ir_w[2:0]);
      cov_op[op]++;
      if (rx == 7) cov_rx_r7++;
      if (rx == ry) cov_rx_eq_ry++;

      case (op)
        OP_MV: begin
          ir_r[rx] = ir_r[ry];
          iss_cyc += LAT_SHORT;
        end
        OP_MVI: begin
          imm_w = imem[ir_r[7]];
          ir_r[7] = 9'(ir_r[7] + 9'd1);
          ir_r[rx] = imm_w;
          iss_cyc += LAT_LONG;
        end
        OP_ADD: begin
          g_reg = 9'(ir_r[rx] + ir_r[ry]);
          ir_r[rx] = g_reg;
          iss_cyc += LAT_LONG;
        end
        OP_SUB: begin
          g_reg = 9'(ir_r[rx] - ir_r[ry]);
          ir_r[rx] = g_reg;
          iss_cyc += LAT_LONG;
        end
        OP_LD: begin
          ir_r[rx] = imem[ir_r[ry]];
          iss_cyc += LAT_LONG;
        end
        OP_ST: begin
          imem[ir_r[ry]] = ir_r[rx];
          if (ir_r[ry] == HALT_ADDR) iss_halt = 1'b1;
          iss_cyc += LAT_LONG;
        end
        OP_MVNZ: begin
          if (g_reg != 9'd0) begin
            ir_r[rx] = ir_r[ry];
            cov_mvnz_taken++;
          end else begin
            cov_mvnz_not++;
          end
          iss_cyc += LAT_SHORT;
        end
        default: begin // OP_ADDF in V3 / op 111 NOP in V2
`ifdef HAS_FPU9
          if (has_fpu) begin
            void'(fpu9_cpu_result(ir_r[rx], ir_r[ry], f_res));
            ir_r[rx] = f_res;
            iss_cyc += LAT_ADDF;
          end else begin
            iss_cyc += LAT_SHORT;
          end
`else
          if (has_fpu) f_res = '0;
          else         f_res = '0;
          iss_cyc += LAT_SHORT;
`endif
        end
      endcase
      steps++;
    end

    `CHECK({name, "_iss_halted"}, 1'b1, iss_halt)
    // run_prog stops at the negedge inside T5 (1 cycle before the rising edge that ends the HALT st)
    `CHECK({name, "_iss_cycles"}, (iss_cyc - 1), dut_cycles)
    mism = 0;
    for (int i = 0; i < 512; i++) begin
      if (mem[i] !== imem[i]) begin
        mism++;
        if (mism <= 5)
          $display("FAIL %s_iss_mem[%03h] exp=%h got=%h", name, i, imem[i], mem[i]);
      end
    end
    `CHECK({name, "_iss_mem_512_match"}, 0, mism)
  endtask

  task automatic print_coverage(input string tag, input bit has_fpu = 1'b0);
    if (has_fpu)
      $display("INFO %s coverage: mv=%0d mvi=%0d add=%0d sub=%0d ld=%0d st=%0d mvnz=%0d(taken=%0d,not=%0d) addf=%0d | Rx=R7:%0d Rx=Ry:%0d",
               tag, cov_op[0], cov_op[1], cov_op[2], cov_op[3], cov_op[4], cov_op[5],
               cov_op[6], cov_mvnz_taken, cov_mvnz_not, cov_op[7], cov_rx_r7, cov_rx_eq_ry);
    else
      $display("INFO %s coverage: mv=%0d mvi=%0d add=%0d sub=%0d ld=%0d st=%0d mvnz=%0d(taken=%0d,not=%0d) op111=%0d | Rx=R7:%0d Rx=Ry:%0d",
               tag, cov_op[0], cov_op[1], cov_op[2], cov_op[3], cov_op[4], cov_op[5],
               cov_op[6], cov_mvnz_taken, cov_mvnz_not, cov_op[7], cov_rx_r7, cov_rx_eq_ry);
  endtask

  // ---------------- run one program ----------------
  task automatic run_prog(input string name, input logic [8:0] lo, input logic [8:0] hi,
                          input int max_cycles = 5000, input int idle_cycles = 0, input int reset_at = 0);
    int c;
    for (int i = 0; i < 512; i++) init_mem[i] = mem[i];
    halted = 1'b0; bad_writes = 0; n_writes = 0;
    wr_lo = int'(lo); wr_hi = int'(hi);
    @(negedge Clock);
    Resetn = 1'b0;
    Run    = 1'b0;
    repeat (2) @(negedge Clock);
    Resetn = 1'b1;
    if (idle_cycles > 0) begin
      logic [8:0] a0;
      int moved;
      repeat (3) @(negedge Clock);
      a0 = ADDR; moved = 0;
      repeat (idle_cycles) begin
        @(negedge Clock);
        if (ADDR !== a0) moved++;
      end
      `CHECK({name, "_no_write_while_run0"}, 0, n_writes)
      `CHECK({name, "_ADDR_still_while_run0"}, 0, moved)
    end
    Run = 1'b1;
    if (reset_at > 0) begin
      repeat (reset_at) @(negedge Clock);
      Resetn = 1'b0;
      repeat (2) @(negedge Clock);
      `CHECK({name, "_W_low_in_reset"}, 1'b0, W)
      Resetn = 1'b1;
    end
    c = 0;
    while (!halted && c < max_cycles) begin
      @(negedge Clock);
      c++;
      if (W === 1'b1 && ADDR == HALT_ADDR) halted = 1'b1;
    end
    @(negedge Clock);
    last_cycles = c;
    `CHECK({name, "_reached_halt"}, 1'b1, halted)
    `CHECK({name, "_no_unexpected_write"}, 0, bad_writes)
    $display("INFO %s: %0d cycles to HALT, %0d writes", name, c, n_writes);
    Run = 1'b0;
  endtask

  task automatic expect_mem(input string name, input logic [8:0] a, input logic [8:0] exp);
    `CHECK(name, exp, mem[a])
  endtask

  // ---------------- V2 programs ----------------
  // Hand calculation for prog_v1_regress:
  //   R0 = 5; R1 = 3 - 5 = -2 = 9'h1FE; R2 = 5 + 3 = 8;
  //   R3 = 0x1FF + 1 = 9'h000 (9-bit overflow); R4 = 1; R5 = a_mv57 + 1 (next PC).
  task automatic prog_v1_regress(input string tag, input int reset_at = 0, input int idle_cycles = 0, input bit has_fpu = 1'b0);
    int a_mv57;
    asm_clear();
    MVI(0, 5);
    MVI(1, 3);
    I(OP_MV,  2, 0);
    I(OP_ADD, 2, 1);
    I(OP_SUB, 1, 0);
    MVI(3, 9'h1FF);
    MVI(4, 1);
    I(OP_ADD, 3, 4);
    a_mv57 = ap;
    I(OP_MV,  5, 7);
    MVI(6, 9'h100);
    for (int r = 0; r <= 5; r++) begin
      I(OP_ST,  r, 6);
      I(OP_ADD, 6, 4);
    end
    HALT(6);
    run_prog({tag, "_v1_regress"}, 9'h100, 9'h105, 5000, idle_cycles, reset_at);
    if (reset_at == 0 && idle_cycles == 0) clean_cycles = last_cycles;
    if (reset_at > 0) `CHECK({tag, "_rst_cycles_match_clean"}, clean_cycles, last_cycles)
    expect_mem({tag, "_v1_mvi_R0"},        9'h100, 9'd5);
    expect_mem({tag, "_v1_sub_neg"},       9'h101, 9'h1FE);
    expect_mem({tag, "_v1_mv_add"},        9'h102, 9'd8);
    expect_mem({tag, "_v1_add_wrap"},      9'h103, 9'h000);
    expect_mem({tag, "_v1_mvi_R4"},        9'h104, 9'd1);
    expect_mem({tag, "_v1_mv_R5_R7_is_next_pc"}, 9'h105, 9'(a_mv57 + 1));
    iss_check({tag, "_v1_regress"}, last_cycles, has_fpu);
  endtask

  // Hand calculation for prog_ldst: mem[040]=0AB -> R4=0AB; mem[041]=155 -> R5=155; mem[050]=0F0 -> R6=0F0 (Rx==Ry).
  task automatic prog_ldst(input string tag, input bit has_fpu = 1'b0);
    asm_clear();
    mem[9'h050] = 9'h0F0;
    MVI(0, 9'h040);
    MVI(1, 9'h0AB);
    I(OP_ST, 1, 0);
    I(OP_LD, 4, 0);
    MVI(2, 9'h041);
    MVI(3, 9'h155);
    I(OP_ST, 3, 2);
    I(OP_LD, 5, 2);
    MVI(6, 9'h050);
    I(OP_LD, 6, 6);
    MVI(0, 9'h100);  I(OP_ST, 4, 0);
    MVI(0, 9'h101);  I(OP_ST, 5, 0);
    MVI(0, 9'h102);  I(OP_ST, 6, 0);
    HALT(6);
    run_prog({tag, "_ldst"}, 9'h040, 9'h102);
    expect_mem({tag, "_st_mem40"},           9'h040, 9'h0AB);
    expect_mem({tag, "_st_mem41"},           9'h041, 9'h155);
    expect_mem({tag, "_preload_untouched"},  9'h050, 9'h0F0);
    expect_mem({tag, "_ld_after_st"},        9'h100, 9'h0AB);
    expect_mem({tag, "_ld_R5"},              9'h101, 9'h155);
    expect_mem({tag, "_ld_RxRy_same"},       9'h102, 9'h0F0);
    iss_check({tag, "_ldst"}, last_cycles, has_fpu);
  endtask

  // Hand calculation for prog_mvnz: 5 iterations (R0=5); in the last one R2=0 -> G=0, so mvnz R3,R1 keeps 077;
  // then add R2,R1 makes G=1 != 0, so mvnz R4,R1 copies 001.
  task automatic prog_mvnz(input string tag, input bit has_fpu = 1'b0);
    asm_clear();
    MVI(0, 0);
    MVI(1, 1);
    MVI(2, 5);
    MVI(3, 9'h077);
    MVI(4, 9'h055);
    I(OP_MV,   5, 7);
    I(OP_ADD,  0, 1);
    I(OP_SUB,  2, 1);
    I(OP_MVNZ, 7, 5);
    I(OP_MVNZ, 3, 1);
    I(OP_ADD,  2, 1);
    I(OP_MVNZ, 4, 1);
    MVI(6, 9'h100);  I(OP_ST, 0, 6);
    MVI(6, 9'h101);  I(OP_ST, 3, 6);
    MVI(6, 9'h102);  I(OP_ST, 4, 6);
    HALT(6);
    run_prog({tag, "_mvnz"}, 9'h100, 9'h102);
    expect_mem({tag, "_loop_5_iterations"},  9'h100, 9'd5);
    expect_mem({tag, "_mvnz_not_taken"},     9'h101, 9'h077);
    expect_mem({tag, "_mvnz_taken"},         9'h102, 9'h001);
    iss_check({tag, "_mvnz"}, last_cycles, has_fpu);
  endtask

  // Hand calculation for prog_jump: mvi R7,#l1 jumps over trap 1EE; mv R7,R2 jumps over trap 1DD -> R0=011, R1=022, R3=033.
  task automatic prog_jump(input string tag, input bit has_fpu = 1'b0);
    int p1, p2, l1, l2;
    asm_clear();
    MVI(0, 9'h011);
    p1 = ap + 1;  MVI(7, 0);
    MVI(0, 9'h1EE);
    l1 = ap;
    MVI(1, 9'h022);
    p2 = ap + 1;  MVI(2, 0);
    I(OP_MV, 7, 2);
    MVI(1, 9'h1DD);
    l2 = ap;
    MVI(3, 9'h033);
    mem[p1] = 9'(l1);
    mem[p2] = 9'(l2);
    MVI(6, 9'h100);  I(OP_ST, 0, 6);
    MVI(6, 9'h101);  I(OP_ST, 1, 6);
    MVI(6, 9'h102);  I(OP_ST, 3, 6);
    HALT(6);
    run_prog({tag, "_jump"}, 9'h100, 9'h102);
    expect_mem({tag, "_jump_mvi_R7_skips"},  9'h100, 9'h011);
    expect_mem({tag, "_jump_mv_R7_skips"},   9'h101, 9'h022);
    expect_mem({tag, "_jump_target_runs"},   9'h102, 9'h033);
    iss_check({tag, "_jump"}, last_cycles, has_fpu);
  endtask

  // Boundary addresses: ld from 000, st/ld at 1FE; in V2 also checks that opcode 111 is a NOP
  task automatic prog_boundary(input string tag, input bit has_fpu = 1'b0);
    logic [8:0] word0;
    asm_clear();
    MVI(0, 9'h000);
    MVI(1, 9'h1FE);
    MVI(2, 9'h15A);
    I(OP_ST, 2, 1);           // mem[1FE] = 15A
    I(OP_LD, 3, 0);           // R3 = mem[000] (the opcode word of mvi R0,#0)
    I(OP_LD, 4, 1);           // R4 = mem[1FE] = 15A
    if (!has_fpu) I(OP_ADDF, 4, 0);  // in V2: opcode 111 must be a NOP (R4 keeps 15A)
    MVI(6, 9'h100);  I(OP_ST, 3, 6);
    MVI(6, 9'h101);  I(OP_ST, 4, 6);
    HALT(6);
    word0 = mem[0];
    run_prog({tag, "_boundary"}, 9'h100, 9'h1FE);
    expect_mem({tag, "_ld_addr_000"}, 9'h100, word0);
    expect_mem({tag, "_ld_addr_1FE"}, 9'h101, 9'h15A);
    expect_mem({tag, "_st_addr_1FE"}, 9'h1FE, 9'h15A);
    iss_check({tag, "_boundary"}, last_cycles, has_fpu);
  endtask

  task automatic run_v2_suite(input string tag, input bit has_fpu = 1'b0);
    for (int i = 0; i < 8; i++) cov_op[i] = 0;
    prog_v1_regress(tag, 0, 0, has_fpu);
    prog_ldst(tag, has_fpu);
    prog_mvnz(tag, has_fpu);
    prog_jump(tag, has_fpu);
    prog_boundary(tag, has_fpu);
    prog_v1_regress({tag, "_rst"}, 23, 0, has_fpu);
    prog_v1_regress({tag, "_idle"}, 0, 30, has_fpu);
  endtask
