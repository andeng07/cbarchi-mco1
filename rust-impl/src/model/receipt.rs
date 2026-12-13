use crate::model::Date;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Receipt {
    pub date: Date,
    pub price: u32,
}