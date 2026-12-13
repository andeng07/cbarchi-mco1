use chrono::{Datelike, NaiveDate};

use crate::model::Date;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Period {
    Daily,
    Weekly,
    Monthly,
    Quarterly,
    Yearly,
}

impl Period {
    pub const ALL: [Self; 5] = [
        Self::Daily,
        Self::Weekly,
        Self::Monthly,
        Self::Quarterly,
        Self::Yearly,
    ];
}

pub fn get_group_identifier(date: &Date, period: Period) -> Vec<u16> {
    match period {
        Period::Daily => vec![date.year, date.month.into(), date.day.into()],
        Period::Weekly => vec![
            date.year,
            NaiveDate::from_ymd_opt(date.year.into(), date.month.into(), date.day.into())
                .unwrap()
                .iso_week()
                .week() as u16,
        ],
        Period::Monthly => vec![date.year, date.month.into()],
        Period::Quarterly => vec![date.year, ((date.month - 1) / 3 + 1).into()],
        Period::Yearly => vec![date.year],
    }
}
