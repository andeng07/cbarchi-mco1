mod loader;
mod model;

use std::time::Instant;

use crate::{
    loader::load,
    model::{Period, get_group_identifier},
};

fn main() {
    let mut revenue: [Vec<u64>; 5] = std::array::from_fn(|_| Vec::new());

    let data_files = ["01_MILLION.txt", "05_MILLION.txt", "10_MILLION.txt"];

    for data_file in data_files {
        let start = Instant::now();

        let receipts = load(data_file);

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

        let elapsed = start.elapsed();

        println!("{:?}", elapsed);
    }
}
