#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Default values
RUNTIME="bun"
CONCURRENCY=10
OUTPUT_DIR="nft-collection"
GENERATE_METADATA=true

show_help() {
    echo -e "${BLUE}🎨 NFT Batch Generation Script${NC}"
    echo -e "${BLUE}=============================${NC}"
    echo ""
    echo "Generate multiple NFT combinations in parallel across different runtimes"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -r, --runtime RUNTIME    Runtime to use: bun, deno, pnpm, rust (default: bun)"
    echo "  -c, --concurrency NUM    Number of parallel processes (default: 10)"
    echo "  -o, --output DIR         Output directory name (default: nft-collection)"
    echo "  -n, --no-metadata        Skip metadata generation"
    echo "  -h, --help              Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                                    # Generate all combinations with Bun (10 concurrent)"
    echo "  $0 -r rust -c 20                    # Use Rust with 20 concurrent processes"
    echo "  $0 -r deno -o my-nfts              # Use Deno, output to my-nfts directory"
    echo "  $0 --runtime pnpm --no-metadata     # Use Node.js/pnpm, skip metadata"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -r|--runtime)
            RUNTIME="$2"
            shift 2
            ;;
        -c|--concurrency)
            CONCURRENCY="$2"
            shift 2
            ;;
        -o|--output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -n|--no-metadata)
            GENERATE_METADATA=false
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "Unknown option $1"
            show_help
            exit 1
            ;;
    esac
done

# Validate runtime
case $RUNTIME in
    bun|deno|pnpm|rust)
        ;;
    *)
        echo -e "${RED}❌ Invalid runtime: $RUNTIME${NC}"
        echo -e "Valid options: bun, deno, pnpm, rust"
        exit 1
        ;;
esac

echo -e "${BLUE}🎨 NFT Batch Generation${NC}"
echo -e "${BLUE}=======================${NC}"
echo -e "🔧 Runtime: ${YELLOW}$RUNTIME${NC}"
echo -e "⚡ Concurrency: ${YELLOW}$CONCURRENCY${NC}"
echo -e "📁 Output: ${YELLOW}$OUTPUT_DIR${NC}"
echo -e "📊 Metadata: ${YELLOW}$([ \"$GENERATE_METADATA\" = true ] && echo \"enabled\" || echo \"disabled\")${NC}"
echo ""

# Get list of background and skin images
BACK_IMAGES=($(ls assets/Back/*.png 2>/dev/null | xargs -n1 basename))
SKIN_IMAGES=($(ls assets/Skin/*.png 2>/dev/null | xargs -n1 basename))

if [ ${#BACK_IMAGES[@]} -eq 0 ] || [ ${#SKIN_IMAGES[@]} -eq 0 ]; then
    echo -e "${RED}❌ No images found in assets/Back/ or assets/Skin/${NC}"
    exit 1
fi

echo -e "🖼️  Found ${GREEN}${#BACK_IMAGES[@]}${NC} background images and ${GREEN}${#SKIN_IMAGES[@]}${NC} skin images"

# Calculate total combinations
TOTAL_COMBINATIONS=$((${#BACK_IMAGES[@]} * ${#SKIN_IMAGES[@]}))
echo -e "🎯 Total possible combinations: ${YELLOW}$TOTAL_COMBINATIONS${NC}"

# Create output directory
mkdir -p "$OUTPUT_DIR"
cd "$RUNTIME" || { echo -e "${RED}❌ Runtime directory '$RUNTIME' not found${NC}"; exit 1; }

# Create a batch generation script
cat > batch_generate.js << 'EOF'
import { combineImagesFromAssets } from './src/image-combiner.js';
import { writeFile } from 'fs/promises';

const processInChunks = async (items, chunkSize, processor) => {
  for (let i = 0; i < items.length; i += chunkSize) {
    const chunk = items.slice(i, i + chunkSize);
    await Promise.all(chunk.map(processor));
  }
};

const generateNFTs = async (backImages, skinImages, concurrency, outputDir, generateMetadata) => {
  const combinations = [];
  let id = 1;
  
  for (const back of backImages) {
    for (const skin of skinImages) {
      combinations.push({
        id,
        back,
        skin,
        filename: `nft-${id.toString().padStart(4, '0')}.png`
      });
      id++;
    }
  }
  
  console.log(`🚀 Generating ${combinations.length} NFTs with ${concurrency} concurrent processes...`);
  
  const startTime = Date.now();
  const metadata = [];
  
  await processInChunks(combinations, concurrency, async (combo) => {
    try {
      await combineImagesFromAssets(
        combo.back,
        combo.skin,
        `../${outputDir}/${combo.filename}`,
        1024
      );
      
      if (generateMetadata) {
        metadata.push({
          id: combo.id,
          name: `NFT #${combo.id}`,
          description: `Unique combination of ${combo.back.replace('.png', '')} and ${combo.skin.replace('.png', '')}`,
          image: combo.filename,
          attributes: [
            {
              trait_type: "Background",
              value: combo.back.replace('.png', '')
            },
            {
              trait_type: "Skin",
              value: combo.skin.replace('.png', '')
            }
          ]
        });
      }
      
      if (combo.id % (concurrency * 5) === 0) {
        console.log(`✅ Generated ${combo.id}/${combinations.length} NFTs`);
      }
    } catch (error) {
      console.error(`❌ Error generating NFT ${combo.id}:`, error);
    }
  });
  
  const totalTime = (Date.now() - startTime) / 1000;
  
  if (generateMetadata && metadata.length > 0) {
    await writeFile(`../${outputDir}/metadata.json`, JSON.stringify(metadata, null, 2));
    console.log(`📄 Metadata saved to ${outputDir}/metadata.json`);
  }
  
  console.log(`🎉 Generated ${metadata.length} NFTs in ${totalTime.toFixed(2)}s`);
  console.log(`🚀 Rate: ${(metadata.length / totalTime).toFixed(2)} NFTs/second`);
};

// Parse command line arguments
const backImages = process.argv[2].split(',');
const skinImages = process.argv[3].split(',');
const concurrency = parseInt(process.argv[4]);
const outputDir = process.argv[5];
const generateMetadata = process.argv[6] === 'true';

generateNFTs(backImages, skinImages, concurrency, outputDir, generateMetadata).catch(console.error);
EOF

# Create TypeScript version for pnpm
if [ "$RUNTIME" = "pnpm" ]; then
    mv batch_generate.js batch_generate.ts
    sed -i "s/import { combineImagesFromAssets } from '\.\/src\/image-combiner\.js';/import { combineImagesFromAssets } from '.\/src\/image-combiner';/" batch_generate.ts
fi

# Prepare image lists
BACK_LIST=$(IFS=,; echo "${BACK_IMAGES[*]}")
SKIN_LIST=$(IFS=,; echo "${SKIN_IMAGES[*]}")

# Run the generation based on runtime
case $RUNTIME in
    bun)
        echo -e "${PURPLE}🚀 Starting Bun NFT generation...${NC}"
        bun run batch_generate.js "$BACK_LIST" "$SKIN_LIST" "$CONCURRENCY" "$OUTPUT_DIR" "$GENERATE_METADATA"
        ;;
    deno)
        echo -e "${PURPLE}🚀 Starting Deno NFT generation...${NC}"
        deno run --allow-read --allow-write --allow-env --allow-sys --allow-ffi batch_generate.js "$BACK_LIST" "$SKIN_LIST" "$CONCURRENCY" "$OUTPUT_DIR" "$GENERATE_METADATA"
        ;;
    pnpm)
        echo -e "${PURPLE}🚀 Starting Node.js/pnpm NFT generation...${NC}"
        npx ts-node batch_generate.ts "$BACK_LIST" "$SKIN_LIST" "$CONCURRENCY" "$OUTPUT_DIR" "$GENERATE_METADATA"
        ;;
    rust)
        echo -e "${PURPLE}🚀 Starting Rust NFT generation...${NC}"
        echo -e "${YELLOW}⚠️  Rust batch generation not yet implemented. Use individual runtime for now.${NC}"
        exit 1
        ;;
esac

# Clean up
rm -f batch_generate.js batch_generate.ts

# Return to root directory
cd ..

# Show results
if [ -d "$OUTPUT_DIR" ]; then
    NFT_COUNT=$(ls "$OUTPUT_DIR"/*.png 2>/dev/null | wc -l)
    echo -e "\n${GREEN}🎉 NFT Generation Complete!${NC}"
    echo -e "📁 Output directory: ${YELLOW}$OUTPUT_DIR${NC}"
    echo -e "🖼️  Generated NFTs: ${GREEN}$NFT_COUNT${NC}"
    echo -e "📊 Metadata file: ${YELLOW}$([ -f \"$OUTPUT_DIR/metadata.json\" ] && echo \"✅ Created\" || echo \"❌ Not created\")${NC}"
    
    if [ "$NFT_COUNT" -gt 0 ]; then
        echo -e "\n${BLUE}Sample files:${NC}"
        ls "$OUTPUT_DIR"/*.png | head -5 | sed 's/^/  📄 /'
        if [ "$NFT_COUNT" -gt 5 ]; then
            echo -e "  ... and $((NFT_COUNT - 5)) more files"
        fi
    fi
else
    echo -e "${RED}❌ Output directory not found. Generation may have failed.${NC}"
    exit 1
fi