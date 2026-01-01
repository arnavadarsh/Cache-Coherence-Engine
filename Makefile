# Sim/Makefile - run many testbenches for L1-L2-MEM hierarchy
IVERILOG = iverilog
VVP = vvp
SRC = .

.PHONY: all midsem random eviction fill_l1 direct_l2 cascade read_write write_alloc multi_shared multi_race multi_random clean run_all

all: midsem

# Midsem: main sequential hierarchy TB
midsem:
	$(IVERILOG) -o simv $(SRC)/tb_hierarchy.v $(SRC)/top_system.v $(SRC)/l1_cache.v $(SRC)/l2_cache.v $(SRC)/main_memory.v
	$(VVP) simv | tee sim_midsem.log
	if [ -f waves.vcd ]; then mv waves.vcd waves_midsem.vcd; fi

case_l1:
	$(IVERILOG) -o simv $(SRC)/tb_case_l1_hit_read.v $(SRC)/top_system.v $(SRC)/l1_cache.v $(SRC)/l2_cache.v $(SRC)/main_memory.v
	$(VVP) simv | tee sim_case_l1_hit_read.log
	if [ -f waves.vcd ]; then mv waves.vcd waves_case_l1_hit_read.vcd; fi

case_l2:
	$(IVERILOG) -o simv $(SRC)/tb_case_l2_hit.v $(SRC)/top_system.v $(SRC)/l1_cache.v $(SRC)/l2_cache.v $(SRC)/main_memory.v
	$(VVP) simv | tee sim_case_l2_hit.log
	if [ -f waves.vcd ]; then mv waves.vcd waves_case_l2_hit.vcd; fi

case_mem:
	$(IVERILOG) -o simv $(SRC)/tb_case_mem_fetch.v $(SRC)/top_system.v $(SRC)/l1_cache.v $(SRC)/l2_cache.v $(SRC)/main_memory.v
	$(VVP) simv | tee sim_case_mem_fetch.log
	if [ -f waves.vcd ]; then mv waves.vcd waves_case_mem_fetch.vcd; fi

writeback_l1:
	$(IVERILOG) -o simv $(SRC)/tb_l1_writeback.v $(SRC)/top_system.v $(SRC)/l1_cache.v $(SRC)/l2_cache.v $(SRC)/main_memory.v
	$(VVP) simv | tee sim_l1_writeback.log
	if [ -f waves.vcd ]; then mv waves.vcd waves_l1_writeback.vcd; fi

writeback_l2:
	$(IVERILOG) -o simv $(SRC)/tb_l2_writeback.v $(SRC)/top_system.v $(SRC)/l1_cache.v $(SRC)/l2_cache.v $(SRC)/main_memory.v
	$(VVP) simv | tee sim_l2_writeback.log
	if [ -f waves.vcd ]; then mv waves.vcd waves_l2_writeback.vcd; fi

writeback_mem:
	$(IVERILOG) -o simv $(SRC)/tb_mem_writeback.v $(SRC)/top_system.v $(SRC)/l1_cache.v $(SRC)/l2_cache.v $(SRC)/main_memory.v
	$(VVP) simv | tee sim_mem_writeback.log
	if [ -f waves.vcd ]; then mv waves.vcd waves_mem_writeback.vcd; fi

# MSI protocol demo: per-line controller + conflict scenarios
msi_demo:
	$(IVERILOG) -o simv $(SRC)/msi_controller.v $(SRC)/tb_msi_conflicts.v
	$(VVP) simv | tee sim_msi_conflicts.log
	if [ -f waves_msi_conflicts.vcd ]; then mv waves_msi_conflicts.vcd waves_msi_conflicts.vcd; fi

# optionally extend run_all to include MSI demo
run_all: midsem case_l1 case_l2 case_mem writeback_l2 writeback_mem writeback_l1 msi_demo

clean:
	rm -f simv waves.vcd waves_*.vcd sim_*.log sim_*.vcd sim_midsem.log