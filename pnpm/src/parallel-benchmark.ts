import { combineImagesFromAssets } from './image-combiner';
import { writeFile } from 'fs/promises';

interface BenchmarkResult {
  runtime: string;
  totalTime: number;
  averageTime: number;
  iterations: number;
  imagesCombination: string;
  processingType: 'sequential' | 'parallel';
  concurrency?: number;
}

async function processInChunks<T>(
  items: T[],
  chunkSize: number,
  processor: (item: T) => Promise<void>
): Promise<void> {
  for (let i = 0; i < items.length; i += chunkSize) {
    const chunk = items.slice(i, i + chunkSize);
    await Promise.all(chunk.map(processor));
  }
}

async function runParallelBenchmark(iterations: number = 100, concurrency: number = 10): Promise<BenchmarkResult> {
  const backImage = 'Angel wings v1.png';
  const skinImage = 'fire.png';
  const combination = `${backImage} + ${skinImage}`;
  
  console.log(`🚀 Starting Node.js/pnpm parallel benchmark: ${iterations} iterations (${concurrency} at a time)`);
  console.log(`📸 Image combination: ${combination}`);
  
  const tasks = Array.from({ length: iterations }, (_, i) => i);
  const times: number[] = [];
  
  const startTime = performance.now();
  
  await processInChunks(tasks, concurrency, async (i) => {
    const taskStartTime = performance.now();
    
    try {
      await combineImagesFromAssets(
        backImage,
        skinImage,
        `parallel-benchmark-${i}.png`,
        1024
      );
      
      const taskEndTime = performance.now();
      const duration = taskEndTime - taskStartTime;
      times.push(duration);
      
      if ((i + 1) % (concurrency * 2) === 0) {
        console.log(`✅ Completed ${i + 1}/${iterations} iterations`);
      }
    } catch (error) {
      console.error(`❌ Error in iteration ${i}:`, error);
    }
  });
  
  const endTime = performance.now();
  const totalTime = endTime - startTime;
  const averageTime = times.reduce((sum, time) => sum + time, 0) / times.length;
  
  const result: BenchmarkResult = {
    runtime: 'Node.js/pnpm',
    totalTime,
    averageTime,
    iterations: times.length,
    imagesCombination: combination,
    processingType: 'parallel',
    concurrency
  };
  
  return result;
}

async function runSequentialBenchmark(iterations: number = 100): Promise<BenchmarkResult> {
  const backImage = 'Angel wings v1.png';
  const skinImage = 'fire.png';
  const combination = `${backImage} + ${skinImage}`;
  
  console.log(`🚀 Starting Node.js/pnpm sequential benchmark: ${iterations} iterations`);
  console.log(`📸 Image combination: ${combination}`);
  
  const times: number[] = [];
  
  const startTime = performance.now();
  
  for (let i = 0; i < iterations; i++) {
    const taskStartTime = performance.now();
    
    try {
      await combineImagesFromAssets(
        backImage,
        skinImage,
        `sequential-benchmark-${i}.png`,
        1024
      );
      
      const taskEndTime = performance.now();
      const duration = taskEndTime - taskStartTime;
      times.push(duration);
      
      if ((i + 1) % 10 === 0) {
        console.log(`✅ Completed ${i + 1}/${iterations} iterations`);
      }
    } catch (error) {
      console.error(`❌ Error in iteration ${i}:`, error);
      break;
    }
  }
  
  const endTime = performance.now();
  const totalTime = endTime - startTime;
  const averageTime = times.reduce((sum, time) => sum + time, 0) / times.length;
  
  const result: BenchmarkResult = {
    runtime: 'Node.js/pnpm',
    totalTime,
    averageTime,
    iterations: times.length,
    imagesCombination: combination,
    processingType: 'sequential'
  };
  
  return result;
}

function printResults(result: BenchmarkResult): void {
  console.log('\n' + '='.repeat(70));
  console.log(`📊 ${result.runtime} ${result.processingType.toUpperCase()} BENCHMARK RESULTS`);
  console.log('='.repeat(70));
  console.log(`🖼️  Images: ${result.imagesCombination}`);
  console.log(`🔄 Iterations: ${result.iterations}`);
  console.log(`🔧 Processing: ${result.processingType}${result.concurrency ? ` (${result.concurrency} concurrent)` : ''}`);
  console.log(`⏱️  Total time: ${(result.totalTime / 1000).toFixed(2)}s`);
  console.log(`📈 Average per image: ${result.averageTime.toFixed(2)}ms`);
  console.log(`🚀 Images/sec: ${(1000 / result.averageTime).toFixed(2)}`);
  console.log(`🏁 Throughput: ${((result.iterations * 1000) / result.totalTime).toFixed(2)} images/sec`);
  console.log('='.repeat(70));
}

async function main() {
  const iterations = parseInt(process.argv[2]) || 100;
  const concurrency = parseInt(process.argv[3]) || 10;
  const mode = process.argv[4] || 'both'; // 'parallel', 'sequential', or 'both'
  
  try {
    if (mode === 'parallel' || mode === 'both') {
      const parallelResult = await runParallelBenchmark(iterations, concurrency);
      printResults(parallelResult);
      
      await writeFile(
        './parallel-benchmark-results.json',
        JSON.stringify(parallelResult, null, 2)
      );
      
      console.log('📄 Parallel results saved to parallel-benchmark-results.json');
    }
    
    if (mode === 'sequential' || mode === 'both') {
      const sequentialResult = await runSequentialBenchmark(iterations);
      printResults(sequentialResult);
      
      await writeFile(
        './sequential-benchmark-results.json',
        JSON.stringify(sequentialResult, null, 2)
      );
      
      console.log('📄 Sequential results saved to sequential-benchmark-results.json');
    }
    
    if (mode === 'both') {
      console.log('\n' + '🔥'.repeat(35));
      console.log('📊 PARALLEL vs SEQUENTIAL COMPARISON');
      console.log('🔥'.repeat(35));
      console.log('Run with specific modes to see detailed comparison');
    }
    
  } catch (error) {
    console.error('❌ Benchmark failed:', error);
    process.exit(1);
  }
}

if (require.main === module) {
  main();
}