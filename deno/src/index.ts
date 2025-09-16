import { combineImagesFromAssets } from './image-combiner.ts';

async function main() {
  const args = Deno.args;
  
  if (args.length < 2) {
    console.log('Usage: deno task start <back-image> <skin-image> [output-name]');
    console.log('Example: deno task start background.jpg skin.png combined.png');
    Deno.exit(1);
  }

  const [backImage, skinImage, outputName] = args;
  
  try {
    await combineImagesFromAssets(backImage, skinImage, outputName);
    console.log('✅ Images combined successfully!');
    
    // Give a small delay to allow Sharp to clean up properly
    await new Promise(resolve => setTimeout(resolve, 100));
    
  } catch (error) {
    console.error('❌ Failed to combine images:', error);
    Deno.exit(1);
  }
}

if (import.meta.main) {
  // Handle unhandled promise rejections gracefully
  globalThis.addEventListener('unhandledrejection', (event) => {
    if (event.reason?.message?.includes('callback is not a function')) {
      // Suppress Sharp cleanup errors
      event.preventDefault();
    }
  });
  
  // Handle uncaught errors gracefully  
  globalThis.addEventListener('error', (event) => {
    if (event.error?.message?.includes('callback is not a function')) {
      // Suppress Sharp cleanup errors
      event.preventDefault();
      Deno.exit(0);
    }
  });
  
  main();
}