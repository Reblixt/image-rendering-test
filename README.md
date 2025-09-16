# Sharp Image Processing Benchmark

This repository contains image combining tools and performance benchmarks across different runtimes:

- **Bun** - Fast all-in-one JavaScript runtime
- **Deno** - Secure-by-default JavaScript runtime  
- **Node.js/pnpm** - Traditional Node.js with pnpm package manager
- **Rust** - Systems programming language with image crate
- **Benchmark Suite** - Performance comparison tools

## Project Structure

```
├── assets/               # Source images (backgrounds & skins)
├── bun/                 # Bun runtime implementation
├── deno/                # Deno runtime implementation  
├── pnpm/                # Node.js/pnpm runtime implementation
├── rust_image/          # Rust implementation using image crate
├── run-benchmarks.sh    # Main benchmark script
└── README.md           # This file
```

## Features

Each project provides a TypeScript-based image combining tool that:
- Combines a background image with a skin/overlay image
- Uses the Sharp library for high-performance image processing
- Resizes images to consistent dimensions (800x600 by default)
- Supports various image formats (PNG, JPEG, etc.)
- Outputs combined images to an `output/` directory

## Available Assets

### Background Images (`assets/Back/`)
- Angel wings v1.png
- Angel wings v2.png

### Skin Images (`assets/Skin/`)
- **Fantasy Sets**: Demon set.png, Merlin set.png, Witch set.png, Grim reaper set.png
- **Monster Sets**: Zombie set.png, Werewolf set.png, Skeleton knight set.png, Mummy set.png
- **Elemental Skins**: fire.png, water.png, earth.png, ice.png, wwind.png
- **Galaxy Variants**: galaxy ver 1.png, Galaxy ver 2.png, Galaxy ver 3.png
- **Character Skins**: default skin.png, Dark brown.png, Grey.png, Bruised skin.png
- **Special Effects**: Diamond skin.png, Robotic skin.png, statue skin.png, Nature.png
- **Style Variants**: girly.png, girly 2.png, dark blue.png
- **Other Sets**: Frakenstein set.png

## Usage

### Bun Project
```bash
cd bun
bun run start "Angel wings v1.png" "galaxy ver 1.png" "angel-galaxy.png"
```

### Deno Project
```bash
cd deno
deno task start "Angel wings v2.png" "fire.png" "angel-fire.png"
```

### Node.js/pnpm Project
```bash
cd pnpm
pnpm start "Angel wings v1.png" "Demon set.png" "angel-demon.png"
```

### Rust Project
```bash
cd rust_image
cargo run --release -- combine "Angel wings v1.png" "Demon set.png" "angel-demon.png"
```

## Examples

Create various combinations:
```bash
# Fantasy warrior with demon skin
cd bun
bun run start "Angel wings v1.png" "Demon set.png" "demon-angel.png"

# Cosmic being
cd deno  
deno task start "Angel wings v2.png" "Galaxy ver 2.png" "cosmic-angel.png"

# Elemental fire angel
cd pnpm  
pnpm start "Angel wings v1.png" "fire.png" "fire-angel.png"

# Lightning-fast Rust version
cd rust_image
cargo run --release -- combine "Angel wings v1.png" "fire.png" "fire-angel.png"
```

The combined images will be saved in the respective project's `output/` directory.

## Benchmarking

### Run Performance Benchmarks

**Full benchmark (100 iterations each):**
```bash
./run-benchmarks.sh
```

**Custom iterations:**
```bash
./run-benchmarks.sh 50  # Run 50 iterations
```

**Individual runtime benchmarks:**
```bash
# Bun only
cd bun && bun run benchmark:100

# Deno only  
cd deno && deno run --allow-read --allow-write --allow-env --allow-sys --allow-ffi benchmark.ts 100

# Node.js/pnpm only
cd pnpm && pnpm run benchmark 100

# Rust only
cd rust_image && cargo run --release -- benchmark 100
```

### Benchmark Output

The benchmark provides:
- ⏱️ **Total execution time**
- 📈 **Average time per operation** 
- 🚀 **Images processed per second**
- 🏆 **Performance comparison**
- 📊 **JSON results** (saved to `benchmark-results.json`)
- 🖼️ **Generated test images** (in `output/` folders)

### Results Location

After running benchmarks:
- `bun/benchmark-results.json` - Bun performance data
- `deno/benchmark-results.json` - Deno performance data  
- `pnpm/benchmark-results.json` - Node.js/pnpm performance data
- `rust_image/benchmark-results.json` - Rust performance data
- `bun/output/benchmark-*.png` - Generated images from Bun
- `deno/output/benchmark-*.png` - Generated images from Deno
- `pnpm/output/benchmark-*.png` - Generated images from Node.js/pnpm
- `rust_image/output/benchmark-*.png` - Generated images from Rust

The benchmark performs identical image operations across all four runtimes for fair comparison. JavaScript runtimes use Sharp library, while Rust uses the native image crate.

## 🚀 Parallel Processing

All runtimes now support parallel processing for batch NFT generation:

**Parallel benchmark comparison:**
```bash
# Bun: Compare parallel vs sequential 
cd bun && bun run compare

# Deno: Run parallel benchmark
cd deno && deno run --allow-read --allow-write --allow-env --allow-sys --allow-ffi parallel-benchmark.ts 100 10

# Node.js/pnpm: Run parallel benchmark  
cd pnpm && pnpm run compare

# Rust: Run parallel benchmark
cd rust_image && cargo run --release -- parallel 100 --concurrency 10 --mode both
```

**Batch NFT Generation:**
```bash
# Generate all possible NFT combinations
./generate-nfts.sh --runtime bun --concurrency 10

# Generate with different runtime and concurrency
./generate-nfts.sh -r rust -c 20 -o my-nft-collection

# See all options
./generate-nfts.sh --help
```

### Performance Insights

From test results (100 iterations):
- **Parallel Processing**: ~8.97 images/sec throughput (10 concurrent)
- **Sequential Processing**: ~4.19 images/sec throughput  
- **Speedup**: ~2.14x faster with parallel processing
- **Concurrency Sweet Spot**: 10-20 concurrent operations for optimal performance