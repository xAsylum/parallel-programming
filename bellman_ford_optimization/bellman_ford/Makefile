CXX = g++
CXXFLAGS = -std=c++17
PTHREADFLAGS = -pthread

GEN = generator
ORIG = original
OPT = pthread_optimized
ORIG_WEAK = original_weak
OPT_WEAK = pthread_optimized_weak

TEST_FILE = test.gen
GRAPH_SIZE = 1000

all: $(GEN) $(ORIG) $(OPT)

$(GEN): generator.cpp
	$(CXX) $(CXXFLAGS) -o $@ $<

$(ORIG): original.cpp
	$(CXX) $(CXXFLAGS) -o $@ $<

$(OPT): pthread_optimized.cpp
	$(CXX) $(CXXFLAGS) $(PTHREADFLAGS) -o $@ $<

weak: $(GEN) $(ORIG_WEAK).cpp $(OPT_WEAK).cpp
	$(CXX) $(CXXFLAGS) -o $(ORIG) $(ORIG_WEAK).cpp
	$(CXX) $(CXXFLAGS) $(PTHREADFLAGS) -o $(OPT) $(OPT_WEAK).cpp

generate: $(GEN)
	@echo $(GRAPH_SIZE) | ./$(GEN) > $(TEST_FILE)
	@echo "Generated test: $(TEST_FILE) (graph of $(GRAPH_SIZE) vertices)"

run: $(TEST_FILE) $(ORIG) $(OPT)
	@echo "=== Running Original ==="
	@{ time ./$(ORIG) < $(TEST_FILE) > $(ORIG).out; } 2> $(ORIG).time

	@echo "=== Running Optimized (pthread) ==="
	@{ time ./$(OPT) < $(TEST_FILE) > $(OPT).out; } 2> $(OPT).time

	@echo "=== Checking Output Consistency ==="
	@diff -q $(ORIG).out $(OPT).out && echo "Outputs OK" || echo "Outputs FAIL"

	@echo "\n=== Timing Results ==="
	@echo "Original:"
	@cat $(ORIG).time
	@echo "Optimized (pthread):"
	@cat $(OPT).time

benchmark: all generate run

clean:
	rm -f $(GEN) $(ORIG) $(OPT) \
	      $(TEST_FILE) *.out *.time

.PHONY: all generate run benchmark clean
