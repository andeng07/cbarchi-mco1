use crate::model::Date;

pub struct Receipt {
    pub date: Date,
    pub price: u32,
}

impl Receipt {
  pub fn to_bytes(&self) -> [u8; 8] {
      let mut bytes = [0u8; 8];

      bytes[0..2].copy_from_slice(&self.date.year.to_le_bytes());
      bytes[2] = self.date.month;
      bytes[3] = self.date.day;
      bytes[4..8].copy_from_slice(&self.price.to_le_bytes());

      bytes
  }
}