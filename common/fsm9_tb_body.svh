// Shared body of the 3 testbenches for the 9-state FSM (Lab 2 Exp1 Table 1, Exp1 Table 2, Exp2).
// The including file (tb_e1_fsm, tb_e1_fsm0, tb_e2_fsm_bin) declares before the `include:
//   localparam int YW                              width of the state code y
//   function automatic logic [YW-1:0] code_of(int s)  code of state s (0 = A ... 8 = I) per the handout table
//   `define FSM_DUT <module name>
// Timing convention: change inputs right after a negedge, check outputs at the next negedge (after exactly 1 posedge).
// Two layers of checks:
//   T01..T08: hand-derived state sequences (A, B, ..., I), converted to codes with code_of (handout table).
//   T09: 20000 random cycles against a model. The model does NOT use the state table: it only counts the length
//        of the current run of equal bits (saturating at 4), so it cannot share a bug with the RTL.

  localparam int A = 0, B = 1, C = 2, D = 3, E = 4, F = 5, G = 6, H = 7, I = 8;

  logic          clk    = 1'b0;
  logic          resetn = 1'b0;
  logic          w      = 1'b0;
  logic [YW-1:0] y;
  logic          z;
  int            errors = 0;

  `FSM_DUT dut (.clk(clk), .resetn(resetn), .w(w), .y(y), .z(z));

  always #5 clk = ~clk;

`ifdef WAVE
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars;
  end
`endif

  initial begin
    #1000000;
    $fatal(1, "TIMEOUT");
  end

  // ---------------- reference model ----------------
  int         run    = 0;       // 0: no bit received yet (A); 1..4: number of equal consecutive bits
  logic       last   = 1'b0;    // bit value of the current run
  logic [8:0] seen   = '0;      // states visited so far (per the model)
  int         z_high = 0;

  // state according to the model: A before any bit; B..E for a run of 0s; F..I for a run of 1s
  function automatic int model_state(input int r, input logic l);
    if (r == 0)  return A;
    else if (!l) return r;          // B..E
    else         return r + 4;      // F..I
  endfunction

  task automatic model_update(input logic rn, input logic wi);
    if (!rn)               begin run = 0; last = 1'b0; end
    else if (run == 0)     begin run = 1; last = wi; end
    else if (wi === last)  begin if (run < 4) run++; end
    else                   begin run = 1; last = wi; end
  endtask

  // One clock pulse: apply the input, wait for the next negedge, update the model and compare DUT vs model.
  task automatic step(input logic rn, input logic wi);
    int s;
    resetn = rn;
    w      = wi;
    @(negedge clk);
    model_update(rn, wi);
    s = model_state(run, last);
    seen[s] = 1'b1;
    if (run == 4) z_high++;
    if (y !== code_of(s) || z !== (run == 4)) begin
      $display("FAIL model_mismatch exp y=%b z=%b got y=%b z=%b @%0t", code_of(s), (run == 4), y, z, $time);
      errors++;
    end
  endtask

  // Check against the hand-derived state (evidence independent of the model).
  task automatic chk(input string name, input int s, input logic ze);
    if (y !== code_of(s) || z !== ze) begin
      $display("FAIL %s exp y=%b z=%b got y=%b z=%b @%0t", name, code_of(s), ze, y, z, $time);
      errors++;
    end else begin
      $display("PASS %s", name);
    end
  endtask

  initial begin
    // initial reset: hold resetn=0 for 2 pulses
    resetn = 1'b0; w = 1'b0;
    repeat (2) @(negedge clk);
    model_update(1'b0, 1'b0);
    chk("T01_reset_to_A", A, 1'b0);

    // T02: five 0s -> B C D E E ; z = 0 0 0 1 1 (overlap on the 5th pulse)
    step(1, 0); chk("T02a_B",             B, 1'b0);
    step(1, 0); chk("T02b_C",             C, 1'b0);
    step(1, 0); chk("T02c_D",             D, 1'b0);
    step(1, 0); chk("T02d_E_z1",          E, 1'b1);
    step(1, 0); chk("T02e_E_overlap_z1",  E, 1'b1);

    // T03: five 1s -> F G H I I ; z = 0 0 0 1 1 (from E, w=1 goes to F)
    step(1, 1); chk("T03a_E_to_F",        F, 1'b0);
    step(1, 1); chk("T03b_G",             G, 1'b0);
    step(1, 1); chk("T03c_H",             H, 1'b0);
    step(1, 1); chk("T03d_I_z1",          I, 1'b1);
    step(1, 1); chk("T03e_I_overlap_z1",  I, 1'b1);

    // T04: leave I / switch back and forth between B and F
    step(1, 0); chk("T04a_I_to_B",        B, 1'b0);
    step(1, 1); chk("T04b_B_to_F",        F, 1'b0);
    step(1, 1); chk("T04c_F_to_G",        G, 1'b0);
    step(1, 0); chk("T04d_G_to_B",        B, 1'b0);

    // T05: break a run midway: D->F and E->F
    step(1, 0); chk("T05a_C",             C, 1'b0);
    step(1, 0); chk("T05b_D",             D, 1'b0);
    step(1, 1); chk("T05c_D_to_F",        F, 1'b0);
    step(1, 0); step(1, 0); step(1, 0);
    chk("T05d_B_to_D_via_C",              D, 1'b0);   // F->B->C->D
    step(1, 0); chk("T05e_E_z1",          E, 1'b1);
    step(1, 1); chk("T05f_E_to_F_z0",     F, 1'b0);

    // T06: synchronous reset: lowering resetn while in E has no effect before the clock edge
    step(1, 0); step(1, 0); step(1, 0); step(1, 0);   // F->B->C->D->E
    chk("T06a_in_E",                      E, 1'b1);
    resetn = 1'b0; w = 1'b0; #1;
    chk("T06b_reset_is_synchronous",      E, 1'b1);   // unchanged before the posedge
    @(negedge clk);
    model_update(1'b0, 1'b0);
    chk("T06c_reset_to_A",                A, 1'b0);

    // T07: after reset counting restarts: three new 0s only reach D, not E
    step(1, 0); step(1, 0); step(1, 0);
    chk("T07_count_restarts_D",           D, 1'b0);

    // T08: reset has priority over w
    step(1, 1); step(1, 1); step(1, 1); step(1, 1);   // D->F->G->H->I
    chk("T08a_in_I",                      I, 1'b1);
    step(0, 1);
    chk("T08b_reset_beats_w",             A, 1'b0);

    // T09: random, 75% keep the previous bit to make long runs, ~1/64 of the cycles have a reset
    seen   = '0;
    z_high = 0;
    for (int i = 0; i < 20000; i++) begin
      logic rn, wi;
      rn = ($urandom_range(0, 63) != 0);
      wi = ($urandom_range(0, 3) == 0) ? ~last : last;
      step(rn, wi);
    end
    $display("INFO random: 20000 chu ky, z=1 trong %0d chu ky", z_high);
    `CHECK("T09a_random_all_9_states_visited", 9'h1FF, seen)
    `CHECK("T09b_random_z_asserted", 1'b1, (z_high > 0))

    `TB_DONE
  end
