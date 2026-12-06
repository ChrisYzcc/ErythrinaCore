# For Generating Verilator Package and Testing

VERILATOR = verilator
GTKWAVE = gtkwave

TOP_NAME = SimTop
OBJ_DIR = $(BUILD_DIR)/obj_dir/$(TOP_NAME)
SIM_TARGET = $(BUILD_DIR)/emu

# Emulator files
EMU_DIR = $(NPC_HOME)/emulator
EMU_CSRC = $(shell find $(EMU_DIR) -name "*.c" -or -name "*.cpp" -or -name "*.cc")

DRAM_SRC = $(shell find $(DRAMSIM_HOME)/src -name "*.o" -and ! -name "main.o")

LLVM_CFLG = $(shell llvm-config-14 --cxxflags) -fPIE
LLVM_LFLG = $(shell llvm-config-14 --libs)

CFLG += -I$(EMU_DIR)/include ${LLVM_CFLG} -I$(DRAMSIM_HOME)/src\
		-DDRAMSIM3_CONFIG=\\\"$(DRAMSIM_HOME)/configs/XiangShan.ini\\\" -DDRAMSIM3_OUTDIR=\\\"$(BUILD_DIR)\\\"
LFLG += ${LLVM_LFLG}
VFLG += --exe -cc --trace-fst -O3 --threads 8 --build -j 4 -CFLAGS "${CFLG}" -LDFLAGS "${LFLG}" --autoflush

ifeq ($(TOP_NAME), SimTop)
VSRCS ?= $(if $(wildcard $(RTL_SIM_DIR)),$(shell find $(abspath $(RTL_SIM_DIR)) -name "*.v" -or -name "*.sv"))
$(filter-out $(SIM_VERILOG_SRC),$(VSRCS)): $(SIM_VERILOG_SRC)
endif

PLAIN_SIM = $(OBJ_DIR)/V$(TOP_NAME)
PGO_DIR = $(OBJ_DIR)/pgo
TRAIN_IMG = $(NPC_HOME)/ready-to-run/coremark-riscv64.bin
PGO_TRAIN_SIM = $(PGO_DIR)/train/V$(TOP_NAME)
PGO_PROFILE = $(PGO_DIR)/profile.vlt
PGO_SIM = $(PGO_DIR)/opt/V$(TOP_NAME)

# Explicit builds default to plain. Run targets reuse the last build/emu selection.
ifneq ($(filter emu verilate,$(MAKECMDGOALS)),)
PGO ?= 0
else ifeq ($(realpath $(SIM_TARGET)),$(abspath $(PGO_SIM)))
PGO ?= 1
endif

SIM_BINARY = $(if $(filter 1,$(PGO)),$(PGO_SIM),$(PLAIN_SIM))

$(PGO_TRAIN_SIM): private PGO_FLAGS = --prof-pgo
$(PGO_SIM): private PGO_FLAGS = $(PGO_PROFILE)
$(PGO_SIM): $(PGO_PROFILE)

SIM_INPUTS = $(SIM_VERILOG_SRC) $(VSRCS) $(EMU_CSRC) $(wildcard $(EMU_DIR)/include/*.h) $(DRAM_SRC)
$(PLAIN_SIM) $(PGO_TRAIN_SIM) $(PGO_SIM): $(SIM_INPUTS) scripts/verilator.mk
	mkdir -p $(@D)
	$(VERILATOR) $(VFLG) --Mdir $(@D) --top-module $(TOP_NAME) $(PGO_FLAGS) $(VSRCS) $(EMU_CSRC) $(DRAM_SRC)
	@touch -c "$@"

# Verilator writes profile.vlt in the training process's working directory.
$(PGO_PROFILE): $(PGO_TRAIN_SIM) $(TRAIN_IMG) scripts/verilator.mk
	@set -e; run_dir=$$(mktemp -d "$(abspath $(@D))/coremark.XXXXXX"); \
	trap 'rm -rf "$$run_dir"' EXIT; \
	cd "$$run_dir"; \
	"$(abspath $(PGO_TRAIN_SIM))" "$(abspath $(TRAIN_IMG))"; \
	grep -q '^profile_data .* -mtask ' profile.vlt || { echo "Missing CoreMark mtask profile" >&2; exit 1; }; \
	mv profile.vlt "$(abspath $@)"

# Switching modes can select a cached binary older than the current link.
.PHONY: $(SIM_TARGET)
$(SIM_TARGET): $(SIM_BINARY)
	@test "$@" -ef "$<" || ln -sfn "$(abspath $<)" "$@"

emu: $(SIM_TARGET)

sim: $(SIM_TARGET)
	$(call git_commit, "sim RTL") # DO NOT REMOVE THIS LINE!!!
	$(SIM_TARGET) $(IMG) $(ARG) 2> $(BUILD_DIR)/stderr.log

topdown:
	@python3 $(NPC_HOME)/scripts/topdown.py

wave:
	$(GTKWAVE) -r .gtkwaverc waveform

.PHONY: emu verilate
