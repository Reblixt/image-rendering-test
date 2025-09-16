import { combineImagesFromAssets } from './image-combiner';

async function main() {
  const args = process.argv.slice(2);
  
  if (args.length < 2) {
    console.log('Usage: bun run src/index.ts <back-image> <skin-image> [output-name]');
    console.log('Example: bun run src/index.ts background.jpg skin.png combined.png');
    process.exit(1);
  }

  const [backImage, skinImage, outputName] = args;
  
  try {
    await combineImagesFromAssets(backImage, skinImage, outputName);
    console.log('✅ Images combined successfully!');
  } catch (error) {
    console.error('❌ Failed to combine images:', error);
    process.exit(1);
  }
}

if (import.meta.main) {
  main();
}