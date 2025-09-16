import { combineImagesFromAssets } from './image-combiner';
import { writeFile } from 'fs/promises';

interface BenchmarkResult {
  runtime: string;
  totalTime: number;
  averageTime: number;
  iterations: number;
  imagesCombination: string;
}

async function runBenchmark(iterations: number = 100): Promise<BenchmarkResult> {
  const backImage = 'Angel wings v1.png';
  const skinImage = 'fire.png';
  const combination = `${backImage} + ${skinImage}`;
  
  console.log(`🚀 Starting Node.js/pnpm benchmark: ${iterations} iterations`);
  console.log(`📸 Image combination: ${combination}`);
  
  const times: number[] = [];
  
  for (let i = 0; i < iterations; i++) {
    const startTime = performance.now();
    
    try {
      await combineImagesFromAssets(
        backImage,
        skinImage,
        `benchmark-${i}.png`,
        1024
      );
      
      const endTime = performance.now();
      const duration = endTime - startTime;
      times.push(duration);
      
      if ((i + 1) % 10 === 0) {
        console.log(`✅ Completed ${i + 1}/${iterations} iterations`);
      }
    } catch (error) {
      console.error(`❌ Error in iteration ${i}:`, error);
      break;
    }
  }
  
  const totalTime = times.reduce((sum, time) => sum + time, 0);
  const averageTime = totalTime / times.length;
  
  const result: BenchmarkResult = {
    runtime: 'Node.js/pnpm',
    totalTime,
    averageTime,
    iterations: times.length,
    imagesCombination: combination
  };
  
  return result;
}

function printResults(result: BenchmarkResult): void {
  console.log('\n' + '='.repeat(60));
  console.log(`📊 ${result.runtime} BENCHMARK RESULTS`);
  console.log('='.repeat(60));
  console.log(`🖼️  Images: ${result.imagesCombination}`);
  console.log(`🔄 Iterations: ${result.iterations}`);
  console.log(`⏱️  Total time: ${(result.totalTime / 1000).toFixed(2)}s`);
  console.log(`📈 Average time: ${result.averageTime.toFixed(2)}ms`);
  console.log(`🚀 Images/sec: ${(1000 / result.averageTime).toFixed(2)}`);
  console.log('='.repeat(60));
}

async function main() {
  const iterations = parseInt(process.argv[2]) || 100;
  
  try {
    const result = await runBenchmark(iterations);
    printResults(result);
    
    // Save results to JSON file
    await writeFile(
      './benchmark-results.json',
      JSON.stringify(result, null, 2)
    );
    
    console.log('📄 Results saved to benchmark-results.json');
  } catch (error) {
    console.error('❌ Benchmark failed:', error);
    process.exit(1);
  }
}

if (require.main === module) {
  main();
}