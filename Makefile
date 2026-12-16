# P1 — mô phỏng. Chạy trong WSL2 hoặc Git Bash (cần make).
#   make sim D=labs/lab0_smoke T=tb_counter4            # chạy 1 testbench
#   make sim D=labs/lab0_smoke T=tb_counter4 WAVE=1     # xuất wave.vcd (Verilator)
#   make sim D=<lab> T=<tb> XRAND=1 SEED=1              # khởi tạo thanh ghi ngẫu nhiên (+verilator+rand+reset+2)
#   make regress                                        # chạy mọi tb_*.sv, ghi log vào results/
#   make lint D=labs/lab0_smoke                         # lint RTL bằng Verilator
#   make sim SIM=questa ...                             # dùng vlog/vsim nếu có (Quartus-bundled)
SIM ?= verilator
D   ?= labs/lab0_smoke
T   ?= tb_counter4
RTL := $(wildcard $(D)/rtl/*.sv)
TBF := $(D)/tb/$(T).sv
BLD := $(HOME)/.cache/p1-build/$(subst /,_,$(D))__$(T)

.PHONY: sim lint regress clean

sim:
ifeq ($(SIM),verilator)
	mkdir -p $(BLD)
	verilator --binary --timing -Wno-TIMESCALEMOD -j 0 --Mdir $(BLD) -Icommon --top-module $(T) $(if $(WAVE),--trace -DWAVE=1) $(if $(XRAND),--x-assign unique --x-initial unique) $(RTL) $(TBF)
	$(BLD)/V$(T) $(if $(XRAND),+verilator+rand+reset+2 $(if $(SEED),+verilator+seed+$(SEED))) $(SIM_ARGS)
else ifeq ($(SIM),questa)
	vlib $(BLD)/work
	vlog -sv -work $(BLD)/work +incdir+common $(RTL) $(TBF)
	vsim -c -work $(BLD)/work $(T) -do "run -all; quit -f"
else
	$(error SIM phải là verilator hoặc questa)
endif

lint:
	verilator --lint-only -Wall -Wno-MULTITOP -Icommon $(RTL)

regress:
	bash scripts/regress.sh

clean:
	rm -rf $(HOME)/.cache/p1-build wave.vcd
