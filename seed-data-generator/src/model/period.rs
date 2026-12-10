use crate::model::Date;
use std::ops::Range;

#[derive(Debug, Clone, Copy)]
pub enum Period {
    Daily,
    Weekly,
    Monthly,
    Quarterly,
    Yearly,
}

pub fn group_by_period(dates: &[Date], period: Period) -> Vec<Range<usize>> {
    if dates.is_empty() {
        return Vec::new();
    }

    let mut groups: Vec<Range<usize>> = Vec::new();

    let mut start: usize = 0;
    let mut previous = get_group_identifier(&dates[start], period);

    for (i, date) in dates.iter().enumerate().skip(1) {
        let current = get_group_identifier(date, period);

        if previous == current {
          continue
        }
        
        groups.push(start..i);
        start = i;
        previous = current
    }

    groups
}

pub fn get_group_identifier(date: &Date, period: Period) -> Vec<u16> {
    match period {
        Period::Daily => vec![date.year, date.month.into(), date.day.into()],
        Period::Weekly => todo!(),
        Period::Monthly => vec![date.year, date.month.into()],
        Period::Quarterly => vec![date.year, ((date.month - 1) / 3 + 1).into()],
        Period::Yearly => vec![date.year],
    }
}
