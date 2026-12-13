mod loader;
mod model;

use std::hint::black_box;
use std::time::{Duration, Instant};

use crate::{
    loader::load,
    model::{Period, get_group_identifier},
};

fn process(receipts: &[model::Receipt]) -> [Vec<u64>; 5] {
    let mut revenue: [Vec<u64>; 5] = std::array::from_fn(|_| Vec::new());

    for (i, receipt) in receipts.iter().enumerate() {
        for (j, period) in Period::ALL.iter().enumerate() {
            if revenue[j].is_empty()
                || (i > 0
                    && get_group_identifier(&receipts[i - 1].date, *period)
                        != get_group_identifier(&receipt.date, *period))
            {
                revenue[j].push(0);
            }

            *revenue[j].last_mut().unwrap() += receipt.price as u64;
        }
    }

    revenue
}

fn main() {
    let data_files = ["01_MILLION.txt", "05_MILLION.txt", "10_MILLION.txt"];
    let iterations = 5;

    for data_file in data_files {
        let load_start = Instant::now();
        let receipts = load(data_file);
        let load_time = load_start.elapsed();

        black_box(process(black_box(&receipts)));

        let mut total_compute = Duration::ZERO;
        let mut max_compute = Duration::ZERO;
        let mut min_compute = Duration::MAX;

        for _ in 0..iterations {
            let start = Instant::now();
            let result = process(black_box(&receipts));
            black_box(result); 
            
            let elapsed = start.elapsed();
            total_compute += elapsed;
            max_compute = max_compute.max(elapsed);
            min_compute = min_compute.min(elapsed);
        }

        let avg_compute = total_compute / iterations;

        println!(
            "{:<15} | Load: {:>10.2?} | Compute Avg: {:>10.2?} | Compute Min: {:>10.2?} | Compute Max: {:>10.2?}",
            data_file, load_time, avg_compute, min_compute, max_compute
        );
    }
}
