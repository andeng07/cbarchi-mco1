mod loader;
mod model;

use crate::{
    loader::load,
    model::{Period, get_group_identifier},
};

fn main() {
    let mut revenue: [Vec<u64>; 5] = std::array::from_fn(|_| Vec::new());

    let receipts = load("data/test.txt");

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

    for (i, revenue) in revenue.iter().enumerate() {
        println!("\n\n\n\n\n{}\n\n\n\n\n", i);

        revenue.iter().for_each(|f| println!("{}", f));
    }
}
