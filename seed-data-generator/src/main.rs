mod cli;
mod generator;
mod model;

use std::io::{BufWriter, Write};

use clap::Parser;
use rand::{RngExt, SeedableRng, rngs::StdRng};

use crate::{
    cli::Args,
    generator::{DailyReceiptGenerator, DistributionGenerator, Generator},
    model::{Date, Period, group_by_period},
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
        let mut output = BufWriter::new(std::fs::File::create(output).map_err(|e| e.to_string())?);

        writeln!(&mut output, "{}", receipts.len()).map_err(|e| e.to_string())?;
        
        let receipts_dates: Vec<Date> = receipts.iter().map(|receipt| receipt.date).collect();

        for period in Period::ALL {
            let count = group_by_period(&receipts_dates, period).len();

            writeln!(&mut output, "{}", count).map_err(|e| e.to_string())?;
        }

        for receipt in receipts {
            writeln!(
                &mut output,
                "{:04}-{:02}-{:02},{:05}",
                receipt.date.year, receipt.date.month, receipt.date.day, receipt.price
            )
            .map_err(|e| e.to_string())?;
        }
    }

    return Ok(());
}
