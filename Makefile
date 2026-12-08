BUILD_DIR := build
DEBUG_DIR := $(BUILD_DIR)/debug
RELEASE_DIR := $(BUILD_DIR)/release

JOBS ?= $(shell nproc)

.DEFAULT_GOAL := release

.PHONY: all debug release run run-debug run-release clean rebuild help test test-debug test-release viewer viewer-debug benchmark benchmark-debug

viewer: release
	./$(RELEASE_DIR)/nbody_viewer

viewer-debug: debug
	./$(DEBUG_DIR)/nbody_viewer

all: release

test: test-debug

test-debug: debug
	ctest --test-dir $(DEBUG_DIR) --output-on-failure

test-release: release
	ctest --test-dir $(RELEASE_DIR) --output-on-failure

debug:
	cmake -S . -B $(DEBUG_DIR) -DCMAKE_BUILD_TYPE=Debug
	cmake --build $(DEBUG_DIR) -j $(JOBS)

release:
	cmake -S . -B $(RELEASE_DIR) -DCMAKE_BUILD_TYPE=Release
	cmake --build $(RELEASE_DIR) -j $(JOBS)

run: run-release

run-debug: debug
	./$(DEBUG_DIR)/nbody

run-release: release
	./$(RELEASE_DIR)/nbody

clean:
	rm -rf $(BUILD_DIR)

rebuild:
	$(MAKE) clean
	$(MAKE) release


benchmark: release
	./$(RELEASE_DIR)/benchmarks/bench_cpu

benchmark-debug: debug
	./$(DEBUG_DIR)/benchmarks/bench_cpu

help:
	@echo "Available commands:"
	@echo "  make              Build release version"
	@echo "  make debug        Build debug version"
	@echo "  make release      Build release version"
	@echo "  make run          Build and run release version"
	@echo "  make run-debug    Build and run debug version"
	@echo "  make run-release  Build and run release version"
	@echo "  make clean        Remove build directory"
	@echo "  make rebuild      Clean and rebuild release version"
	@echo "  make help         Show available commands"