# cbarchi-mco1

The same receipt-processing benchmark, implemented three times - in **C**, **x86-64 assembly**, and **Rust** - with a deterministic **seed data generator** that gives every implementation identical input.

## How it works

1. The seed data generator produces a dataset of receipts from a seed and a date range.
2. Each implementation loads the dataset and aggregates revenue by day, week, month, quarter, and year.
3. Because generation is deterministic (same seed + arguments = same dataset), the implementations can be timed against the exact same input.

## The workload

Every receipt is a date and a price. Each implementation groups receipts into daily, weekly, monthly, quarterly, and yearly periods, then sums the prices within each period. Weeks follow ISO week numbering.

## Data format

A generated `.txt` file looks like this:

```text
<total number of receipts>
<number of daily groups>
<number of weekly groups>
<number of monthly groups>
<number of quarterly groups>
<number of yearly groups>
YYYY-MM-DD,<price in cents>
...
```

Each receipt line holds the date and an integer price in cents (for example, `01234` is 12.34).

## Repository layout

| Folder | Contents |
|---|---|
| `seed-data-generator/` | Rust CLI that generates deterministic datasets |
| `c-impl/` | C implementation |
| `asm-impl/` | x86-64 assembly processor with a C loader and driver |
| `rust-impl/` | Rust implementation with a benchmark harness |

## Quick start

### 1. Generate the datasets

Run the generator from `seed-data-generator/`:

**Linux / macOS**

```bash
cd seed-data-generator

cargo run -- --seed 314159 --min 1000000 --max 1000000 --start-date 2016-01-01 --output 01_MILLION.txt

cargo run -- --seed 314159 --min 5000000 --max 5000000 --start-date 2016-01-01 --output 05_MILLION.txt

cargo run -- --seed 314159 --min 10000000 --max 10000000 --start-date 2016-01-01 --output 10_MILLION.txt
```

### 2. Add the data to an implementation

Copy the generated files into the implementation's `data/` folder, for example `rust-impl/data/`.

### 3. Run an implementation

Navigate to the implementation's folder and follow its README - for more info, go to the folder. For example, see [`rust-impl/`](rust-impl/) for prerequisites and how to run it.
