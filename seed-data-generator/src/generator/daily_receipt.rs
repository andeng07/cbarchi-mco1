use chrono::{Datelike, Days, NaiveDate};
use rand::{RngExt, rngs::StdRng};

use crate::{
    generator::Generator,
    model::{Date, Receipt},
};

pub struct DailyReceiptGenerator<'a> {
    pub rng: &'a mut StdRng,
    pub daily_distribution: &'a [usize],
    pub start_date: &'a NaiveDate,
}

impl Generator<Vec<Receipt>> for DailyReceiptGenerator<'_> {
    fn generate(&mut self) -> Vec<Receipt> {
        let mut receipts: Vec<Receipt> = Vec::new();

        let dates = std::iter::successors(Some(*self.start_date), |date| {
            date.checked_add_days(Days::new(1))
        });

        for (date, receipts_count) in dates.zip(self.daily_distribution.iter()) {
            for _ in 0..*receipts_count {
                let price = self.rng.random_range(10000..99999);

                let date = Date {
                    year: date.year() as u16,
                    month: date.month() as u8,
                    day: date.day() as u8,
                };

                let receipt = Receipt {
                    date: date,
                    price: price,
                };

                receipts.push(receipt);
            }
        }

        receipts
    }
}
