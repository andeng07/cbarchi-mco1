mod cli;
mod generator;
mod model;

use std::io::Write;

use clap::Parser;
use rand::{RngExt, SeedableRng, rngs::StdRng};

use crate::{
    cli::Args,
    generator::{DailyReceiptGenerator, DistributionGenerator, Generator},
};

fn main() -> Result<(), String> {
    let args = Args::parse();

    args.validate()?;

    let Args {
        seed,
        min,
        max,
        start_date,
        output,
    } = args;

    let mut rng = StdRng::seed_from_u64(seed);

    let amount: usize = rng.random_range(min..=max);

    let daily_distribution = DistributionGenerator {
        rng: &mut rng,
        amount: amount,
    }
    .generate();

    let receipts = DailyReceiptGenerator {
        rng: &mut rng,
        daily_distribution: &daily_distribution,
        start_date: &start_date,
    }
    .generate();

    if let Some(output) = output {
        let mut output = std::fs::File::create(output).map_err(|e| e.to_string())?;

        let bytes: Vec<u8> = receipts.iter().flat_map(|r| r.to_bytes()).collect();

        output
            .write_all(&bytes)
            .expect("Unable to save receipts to file.");
    }

    return Ok(());
}
