mod image_combiner;

use anyhow::Result;
use clap::{Parser, Subcommand};
use serde::Serialize;
use std::time::Instant;
use tokio::fs;
use futures::future::join_all;

#[derive(Parser)]
#[command(name = "rust_image")]
#[command(about = "Rust image combining tool with benchmarking")]
struct Cli {
    #[command(subcommand)]
    command: Commands,
}

#[derive(Subcommand)]
enum Commands {
    /// Combine two images
    Combine {
        /// Background image name
        back_image: String,
        /// Skin image name  
        skin_image: String,
        /// Output image name
        output: String,
        /// Optional size (creates square image)
        #[arg(short, long)]
        size: Option<u32>,
    },
    /// Run benchmark
    Benchmark {
        /// Number of iterations
        #[arg(default_value = "100")]
        iterations: u32,
    },
    /// Run parallel benchmark
    Parallel {
        /// Number of iterations
        #[arg(default_value = "100")]
        iterations: u32,
        /// Concurrency level
        #[arg(short, long, default_value = "10")]
        concurrency: usize,
        /// Processing mode: parallel, sequential, or both
        #[arg(short, long, default_value = "both")]
        mode: String,
    },
}

#[derive(Serialize)]
struct BenchmarkResult {
    runtime: String,
    total_time: f64,
    average_time: f64,
    iterations: u32,
    images_combination: String,
    processing_type: Option<String>,
    concurrency: Option<usize>,
}

#[tokio::main]
async fn main() -> Result<()> {
    let cli = Cli::parse();

    match cli.command {
        Commands::Combine { back_image, skin_image, output, size } => {
            image_combiner::combine_images_from_assets(
                &back_image,
                &skin_image, 
                &output,
                size,
            )?;
        },
        Commands::Benchmark { iterations } => {
            run_benchmark(iterations).await?;
        },
        Commands::Parallel { iterations, concurrency, mode } => {
            run_parallel_benchmark(iterations, concurrency, &mode).await?;
        },
    }

    Ok(())
}

async fn run_benchmark(iterations: u32) -> Result<()> {
    let back_image = "Angel wings v1.png";
    let skin_image = "fire.png";
    let combination = format!("{} + {}", back_image, skin_image);
    
    println!("🚀 Starting Rust benchmark: {} iterations", iterations);
    println!("📸 Image combination: {}", combination);
    
    let mut times = Vec::new();
    
    for i in 0..iterations {
        let start_time = Instant::now();
        
        match image_combiner::combine_images_from_assets(
            back_image,
            skin_image,
            &format!("benchmark-{}.png", i),
            Some(1024),
        ) {
            Ok(()) => {
                let duration = start_time.elapsed();
                times.push(duration.as_secs_f64() * 1000.0); // Convert to milliseconds
                
                if (i + 1) % 10 == 0 {
                    println!("✅ Completed {}/{} iterations", i + 1, iterations);
                }
            },
            Err(e) => {
                eprintln!("❌ Error in iteration {}: {}", i, e);
                break;
            }
        }
    }
    
    let total_time: f64 = times.iter().sum();
    let average_time = total_time / times.len() as f64;
    
    let result = BenchmarkResult {
        runtime: "Rust".to_string(),
        total_time,
        average_time,
        iterations: times.len() as u32,
        images_combination: combination,
        processing_type: Some("sequential".to_string()),
        concurrency: None,
    };
    
    print_results(&result);
    
    // Save results to JSON file
    let json_data = serde_json::to_string_pretty(&result)?;
    fs::write("benchmark-results.json", json_data).await?;
    
    println!("📄 Results saved to benchmark-results.json");
    
    Ok(())
}

fn print_results(result: &BenchmarkResult) {
    let header_width = if result.processing_type.is_some() { 70 } else { 60 };
    let processing_info = match (&result.processing_type, &result.concurrency) {
        (Some(ptype), Some(conc)) => format!(" {} ({})", ptype.to_uppercase(), conc),
        (Some(ptype), None) => format!(" {}", ptype.to_uppercase()),
        _ => String::new(),
    };
    
    println!("\n{}", "=".repeat(header_width));
    println!("📊 {}{} BENCHMARK RESULTS", result.runtime, processing_info);
    println!("{}", "=".repeat(header_width));
    println!("🖼️  Images: {}", result.images_combination);
    println!("🔄 Iterations: {}", result.iterations);
    
    if let (Some(ptype), conc) = (&result.processing_type, &result.concurrency) {
        let conc_info = conc.map_or(String::new(), |c| format!(" ({} concurrent)", c));
        println!("🔧 Processing: {}{}", ptype, conc_info);
    }
    
    println!("⏱️  Total time: {:.2}s", result.total_time / 1000.0);
    println!("📈 Average per image: {:.2}ms", result.average_time);
    println!("🚀 Images/sec: {:.2}", 1000.0 / result.average_time);
    
    if result.processing_type.is_some() {
        let throughput = (result.iterations as f64 * 1000.0) / result.total_time;
        println!("🏁 Throughput: {:.2} images/sec", throughput);
    }
    
    println!("{}", "=".repeat(header_width));
}

async fn run_parallel_benchmark(iterations: u32, concurrency: usize, mode: &str) -> Result<()> {
    match mode {
        "parallel" => {
            let result = run_parallel_benchmark_impl(iterations, concurrency).await?;
            print_results(&result);
            save_result(&result, "parallel-benchmark-results.json").await?;
            println!("📄 Parallel results saved to parallel-benchmark-results.json");
        },
        "sequential" => {
            let result = run_sequential_benchmark_impl(iterations).await?;
            print_results(&result);
            save_result(&result, "sequential-benchmark-results.json").await?;
            println!("📄 Sequential results saved to sequential-benchmark-results.json");
        },
        "both" => {
            let parallel_result = run_parallel_benchmark_impl(iterations, concurrency).await?;
            print_results(&parallel_result);
            save_result(&parallel_result, "parallel-benchmark-results.json").await?;
            println!("📄 Parallel results saved to parallel-benchmark-results.json");
            
            let sequential_result = run_sequential_benchmark_impl(iterations).await?;
            print_results(&sequential_result);
            save_result(&sequential_result, "sequential-benchmark-results.json").await?;
            println!("📄 Sequential results saved to sequential-benchmark-results.json");
            
            println!("\n{}", "🔥".repeat(35));
            println!("📊 PARALLEL vs SEQUENTIAL COMPARISON");
            println!("{}", "🔥".repeat(35));
            
            let speedup = sequential_result.total_time / parallel_result.total_time;
            println!("🚀 Parallel is {:.2}x faster overall", speedup);
            
            let throughput_parallel = (parallel_result.iterations as f64 * 1000.0) / parallel_result.total_time;
            let throughput_sequential = (sequential_result.iterations as f64 * 1000.0) / sequential_result.total_time;
            println!("📈 Throughput improvement: {:.2}x", throughput_parallel / throughput_sequential);
        },
        _ => {
            eprintln!("❌ Invalid mode. Use: parallel, sequential, or both");
            std::process::exit(1);
        }
    }
    
    Ok(())
}

async fn run_parallel_benchmark_impl(iterations: u32, concurrency: usize) -> Result<BenchmarkResult> {
    let back_image = "Angel wings v1.png";
    let skin_image = "fire.png";
    let combination = format!("{} + {}", back_image, skin_image);
    
    println!("🚀 Starting Rust parallel benchmark: {} iterations ({} at a time)", iterations, concurrency);
    println!("📸 Image combination: {}", combination);
    
    let mut times = Vec::new();
    let start_time = Instant::now();
    
    // Process in chunks of the specified concurrency
    for chunk_start in (0..iterations).step_by(concurrency) {
        let chunk_end = std::cmp::min(chunk_start + concurrency as u32, iterations);
        let chunk_tasks: Vec<_> = (chunk_start..chunk_end).map(|i| {
            let back_img = back_image.to_string();
            let skin_img = skin_image.to_string();
            tokio::spawn(async move {
                let task_start = Instant::now();
                match image_combiner::combine_images_from_assets(
                    &back_img,
                    &skin_img,
                    &format!("parallel-benchmark-{}.png", i),
                    Some(1024),
                ) {
                    Ok(()) => {
                        let duration = task_start.elapsed().as_secs_f64() * 1000.0;
                        Some(duration)
                    },
                    Err(e) => {
                        eprintln!("❌ Error in iteration {}: {}", i, e);
                        None
                    }
                }
            })
        }).collect();
        
        let chunk_results = join_all(chunk_tasks).await;
        for result in chunk_results {
            if let Ok(Some(duration)) = result {
                times.push(duration);
            }
        }
        
        if (chunk_end) % (concurrency as u32 * 2) == 0 || chunk_end == iterations {
            println!("✅ Completed {}/{} iterations", chunk_end, iterations);
        }
    }
    
    let total_time = start_time.elapsed().as_secs_f64() * 1000.0;
    let average_time = times.iter().sum::<f64>() / times.len() as f64;
    
    Ok(BenchmarkResult {
        runtime: "Rust".to_string(),
        total_time,
        average_time,
        iterations: times.len() as u32,
        images_combination: combination,
        processing_type: Some("parallel".to_string()),
        concurrency: Some(concurrency),
    })
}

async fn run_sequential_benchmark_impl(iterations: u32) -> Result<BenchmarkResult> {
    let back_image = "Angel wings v1.png";
    let skin_image = "fire.png";
    let combination = format!("{} + {}", back_image, skin_image);
    
    println!("🚀 Starting Rust sequential benchmark: {} iterations", iterations);
    println!("📸 Image combination: {}", combination);
    
    let mut times = Vec::new();
    let start_time = Instant::now();
    
    for i in 0..iterations {
        let task_start = Instant::now();
        
        match image_combiner::combine_images_from_assets(
            back_image,
            skin_image,
            &format!("sequential-benchmark-{}.png", i),
            Some(1024),
        ) {
            Ok(()) => {
                let duration = task_start.elapsed().as_secs_f64() * 1000.0;
                times.push(duration);
                
                if (i + 1) % 10 == 0 {
                    println!("✅ Completed {}/{} iterations", i + 1, iterations);
                }
            },
            Err(e) => {
                eprintln!("❌ Error in iteration {}: {}", i, e);
                break;
            }
        }
    }
    
    let total_time = start_time.elapsed().as_secs_f64() * 1000.0;
    let average_time = times.iter().sum::<f64>() / times.len() as f64;
    
    Ok(BenchmarkResult {
        runtime: "Rust".to_string(),
        total_time,
        average_time,
        iterations: times.len() as u32,
        images_combination: combination,
        processing_type: Some("sequential".to_string()),
        concurrency: None,
    })
}

async fn save_result(result: &BenchmarkResult, filename: &str) -> Result<()> {
    let json_data = serde_json::to_string_pretty(result)?;
    fs::write(filename, json_data).await?;
    Ok(())
}
