LEVEL ?= test
PERF_IMG = $(NPC_HOME)/ready-to-run/microbench-riscv64-$(LEVEL).bin
PERF_ARG = -t

run-micro: $(SIM_TARGET)
	$(call git_commit, "run microbench")
	$(SIM_TARGET) -d $(DIFF_SO) $(PERF_IMG) $(PERF_ARG) 2> $(BUILD_DIR)/stderr.log

COREMARK_IMG = $(NPC_HOME)/ready-to-run/coremark-riscv64.bin
run-coremark: $(SIM_TARGET)
	$(call git_commit, "run coremark")
	$(SIM_TARGET) -d $(DIFF_SO) $(COREMARK_IMG) $(PERF_ARG) 2> $(BUILD_DIR)/stderr.log

ifndef CLK_FREQ_MHZ
CLK_FREQ_MHZ := $(shell awk -F= '/^[[:space:]]*frequency_mhz[[:space:]]*=/ { print $$2 + 0; exit }' scripts/ecc.toml)
endif
ECC_PERF_DIR := $(BUILD_DIR)/ecc/PerfTop-$(CLK_FREQ_MHZ)MHz

$(ECC_PERF_DIR)/ecc.toml: scripts/ecc.toml
	@mkdir -p "$(@D)"
	@cp "$<" "$@.$$$$" && mv "$@.$$$$" "$@"

perf: $(PERF_VERILOG_SRC) $(ECC_PERF_DIR)/ecc.toml
	ecc run --project "$(ECC_PERF_DIR)" --workspace synth --overwrite \
		--set "design.frequency_mhz=$(CLK_FREQ_MHZ)"

.PHONY: perf run-micro