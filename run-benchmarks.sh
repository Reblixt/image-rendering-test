#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default number of iterations
ITERATIONS=${1:-100}

echo -e "${BLUE}🔥 Sharp Image Processing Benchmark${NC}"
echo -e "${BLUE}====================================${NC}"
echo -e "Running ${YELLOW}${ITERATIONS}${NC} iterations for each runtime\n"
echo -e "${BLUE}🏁 Testing 4 runtimes: Bun vs Deno vs Node.js/pnpm vs Rust${NC}\n"

# Function to run benchmark and capture results
run_benchmark() {
    local runtime=$1
    local dir=$2
    local command=$3
    
    echo -e "${BLUE}📦 Testing ${runtime}...${NC}"
    
    cd "$dir" || exit 1
    
    # Clear previous outputs
    rm -rf output/benchmark-*.png
    rm -f benchmark-results.json
    
    # Run benchmark
    if eval "$command"; then
        echo -e "${GREEN}✅ ${runtime} benchmark completed successfully${NC}\n"
        
        # Show file count
        local file_count=$(ls output/benchmark-*.png 2>/dev/null | wc -l)
        echo -e "Generated ${YELLOW}${file_count}${NC} image files\n"
        
        return 0
    else
        echo -e "${RED}❌ ${runtime} benchmark failed${NC}\n"
        return 1
    fi
}

# Store current directory
ORIGINAL_DIR=$(pwd)

# Run Bun benchmark
echo -e "${BLUE}🏃‍♂️ Running Bun benchmark...${NC}"
run_benchmark "Bun" "bun" "bun run benchmark.ts $ITERATIONS"
BUN_SUCCESS=$?

# Return to original directory
cd "$ORIGINAL_DIR"

# Run Deno benchmark
echo -e "${BLUE}🏃‍♂️ Running Deno benchmark...${NC}"
run_benchmark "Deno" "deno" "deno run --allow-read --allow-write --allow-env --allow-sys --allow-ffi benchmark.ts $ITERATIONS"
DENO_SUCCESS=$?

# Return to original directory
cd "$ORIGINAL_DIR"

# Run Node.js/pnpm benchmark
echo -e "${BLUE}🏃‍♂️ Running Node.js/pnpm benchmark...${NC}"
run_benchmark "Node.js/pnpm" "pnpm" "pnpm run benchmark $ITERATIONS"
PNPM_SUCCESS=$?

# Return to original directory
cd "$ORIGINAL_DIR"

# Run Rust benchmark
echo -e "${BLUE}🏃‍♂️ Running Rust benchmark...${NC}"
run_benchmark "Rust" "rust_image" "cargo run --release -- benchmark $ITERATIONS"
RUST_SUCCESS=$?

# Return to original directory
cd "$ORIGINAL_DIR"

# Compare results
echo -e "${BLUE}📊 COMPARISON RESULTS${NC}"
echo -e "${BLUE}=====================${NC}"

SUCCESSFUL_RUNS=0
if [ $BUN_SUCCESS -eq 0 ]; then ((SUCCESSFUL_RUNS++)); fi
if [ $DENO_SUCCESS -eq 0 ]; then ((SUCCESSFUL_RUNS++)); fi
if [ $PNPM_SUCCESS -eq 0 ]; then ((SUCCESSFUL_RUNS++)); fi
if [ $RUST_SUCCESS -eq 0 ]; then ((SUCCESSFUL_RUNS++)); fi

if [ $SUCCESSFUL_RUNS -gt 0 ]; then
    echo -e "${GREEN}${SUCCESSFUL_RUNS}/4 benchmarks completed successfully!${NC}\n"
    
    # Extract and compare results
    BUN_RESULT=$(cd bun && cat benchmark-results.json 2>/dev/null)
    DENO_RESULT=$(cd deno && cat benchmark-results.json 2>/dev/null)
    PNPM_RESULT=$(cd pnpm && cat benchmark-results.json 2>/dev/null)
    RUST_RESULT=$(cd rust_image && cat benchmark-results.json 2>/dev/null)
    
    echo -e "${YELLOW}Performance Summary:${NC}"
    
    # Extract average times
    if [ -n "$BUN_RESULT" ]; then
        BUN_AVG=$(echo "$BUN_RESULT" | grep '"averageTime"' | grep -o '[0-9.]*' | head -1)
        echo -e "• Bun average: ${GREEN}${BUN_AVG}ms${NC}"
    fi
    
    if [ -n "$DENO_RESULT" ]; then
        DENO_AVG=$(echo "$DENO_RESULT" | grep '"averageTime"' | grep -o '[0-9.]*' | head -1)
        echo -e "• Deno average: ${GREEN}${DENO_AVG}ms${NC}"
    fi
    
    if [ -n "$PNPM_RESULT" ]; then
        PNPM_AVG=$(echo "$PNPM_RESULT" | grep '"averageTime"' | grep -o '[0-9.]*' | head -1)
        echo -e "• Node.js/pnpm average: ${GREEN}${PNPM_AVG}ms${NC}"
    fi
    
    if [ -n "$RUST_RESULT" ]; then
        RUST_AVG=$(echo "$RUST_RESULT" | grep '"average_time"' | grep -o '[0-9.]*' | head -1)
        echo -e "• Rust average: ${GREEN}${RUST_AVG}ms${NC}"
    fi
    
    # Determine winner among successful runs
    if [ -n "$BUN_AVG" ] || [ -n "$DENO_AVG" ] || [ -n "$PNPM_AVG" ] || [ -n "$RUST_AVG" ]; then
        # Use a more robust approach to find the winner
        WINNER_SCRIPT="
        BEGIN {
            min = 999999
            winner = \"Unknown\"
            
            if (\"$BUN_AVG\" != \"\" && $BUN_AVG < min) { min = $BUN_AVG; winner = \"Bun\" }
            if (\"$DENO_AVG\" != \"\" && $DENO_AVG < min) { min = $DENO_AVG; winner = \"Deno\" }
            if (\"$PNPM_AVG\" != \"\" && $PNPM_AVG < min) { min = $PNPM_AVG; winner = \"Node.js/pnpm\" }
            if (\"$RUST_AVG\" != \"\" && $RUST_AVG < min) { min = $RUST_AVG; winner = \"Rust\" }
            
            print winner
        }"
        WINNER=$(awk "$WINNER_SCRIPT")
        echo -e "\n🏆 ${GREEN}${WINNER} is the fastest!${NC}"
    fi
else
    echo -e "${RED}All benchmarks failed!${NC}"
    if [ $BUN_SUCCESS -ne 0 ]; then
        echo -e "${RED}❌ Bun benchmark failed${NC}"
    fi
    if [ $DENO_SUCCESS -ne 0 ]; then
        echo -e "${RED}❌ Deno benchmark failed${NC}"
    fi
    if [ $PNPM_SUCCESS -ne 0 ]; then
        echo -e "${RED}❌ Node.js/pnpm benchmark failed${NC}"
    fi
    if [ $RUST_SUCCESS -ne 0 ]; then
        echo -e "${RED}❌ Rust benchmark failed${NC}"
    fi
fi

echo -e "\n${BLUE}📁 Check the following directories for detailed results:${NC}"
echo -e "• ${YELLOW}bun/benchmark-results.json${NC}"
echo -e "• ${YELLOW}deno/benchmark-results.json${NC}"
echo -e "• ${YELLOW}pnpm/benchmark-results.json${NC}"
echo -e "• ${YELLOW}rust_image/benchmark-results.json${NC}"
echo -e "• ${YELLOW}bun/output/${NC} (generated images)"
echo -e "• ${YELLOW}deno/output/${NC} (generated images)"
echo -e "• ${YELLOW}pnpm/output/${NC} (generated images)"
echo -e "• ${YELLOW}rust_image/output/${NC} (generated images)"