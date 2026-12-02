CXX = g++
CXXFLAGS = -O3 -std=c++17
OMPFLAGS = -fopenmp

GEN = generator
ORIG = original
OMPOPT = omp_optimized

TEST_FILE = test.gen
TEST_SIZE = 100

all: $(GEN) $(ORIG) $(OMPOPT)

$(GEN): generator.cpp
	$(CXX) $(CXXFLAGS) -o $@ $<

$(ORIG): original.cpp
	$(CXX) $(CXXFLAGS) -o $@ $<

$(OMPOPT): omp_optimized.cpp
	$(CXX) $(CXXFLAGS) $(OMPFLAGS) -o $@ $<


generate: $(GEN)
	@echo $(TEST_SIZE) | ./$(GEN) > $(TEST_FILE)
	@echo "Generated test: $(TEST_FILE) ($(TEST_SIZE) cases)"

run: $(TEST_FILE) $(ORIG) $(OMPOPT)
	@echo "=== Running Original ==="
	@{ time ./$(ORIG) < $(TEST_FILE) > $(ORIG).out; } 2> $(ORIG).time

	@echo "=== Running Optimized (OpenMP) ==="
	@{ time ./$(OMPOPT) < $(TEST_FILE) > $(OMPOPT).out; } 2> $(OMPOPT).time

	@echo "=== Checking Output Consistency ==="
	@diff -q $(ORIG).out $(OMPOPT).out && echo "Outputs OK" || echo "Outputs FAIL"

	@echo "\n=== Timing Results ==="
	@echo "Original:"
	@cat $(ORIG).time
	@echo "\nOptimized (OpenMP):"
	@cat $(OMPOPT).time

benchmark: all generate run

clean:
	rm -f $(GEN) $(ORIG) $(OMPOPT) \
	      $(TEST_FILE) *.out *.time

.PHONY: all generate run benchmark clean
