use crate::model::{Date, Receipt};
use std::{fs, path::Path};

pub fn load(file_name: &str) -> Vec<Receipt> {
    let path = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("data")
        .join(file_name);

    let contents = fs::read_to_string(path).unwrap();
    let mut lines = contents.lines();

    let total_size: usize = lines.next().unwrap().parse().unwrap();

    for _ in 0..5 {
        lines.next();
    }

    let mut receipts = Vec::with_capacity(total_size);

    for line in lines {
        let (date, price) = line.split_once(',').unwrap();
        let (year, month_day) = date.split_once('-').unwrap();
        let (month, day) = month_day.split_once('-').unwrap();

        receipts.push(Receipt {
            date: Date {
                year: year.parse().unwrap(),
                month: month.parse().unwrap(),
                day: day.parse().unwrap(),
            },
            price: price.parse().unwrap(),
        });
    }

    receipts
}
