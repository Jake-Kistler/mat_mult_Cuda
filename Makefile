# ==========================
# CUDA Makefile
# ==========================

# Compiler and flags
NVCC        := nvcc
ARCH        := sm_75             # adjust for your GPU (sm_86 for RTX 30xx, sm_89 for RTX 40xx)
NVCC_FLAGS  := -O2 -arch=$(ARCH) -std=c++17 -Wno-deprecated-gpu-targets

# Targets
TARGET      := basic_mat_mult
SRC         := basic_mat_mult.cu

# Default target
all: $(TARGET)

# Compile CUDA source
$(TARGET): $(SRC)
	$(NVCC) $(NVCC_FLAGS) -o $@ $^

# Run the program
run: $(TARGET)
	./$(TARGET)

# Clean build files
clean:
	rm -f $(TARGET) results.csv

# Full rebuild
rebuild: clean all

# Convenience target: build + run
test: rebuild run

# ==========================
# Usage:
#   make          → compile only
#   make run      → compile (if needed) + run
#   make clean    → delete binary + CSV
#   make rebuild  → force full rebuild
#   make test     → rebuild + run
# ==========================
