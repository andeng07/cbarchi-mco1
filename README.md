# cbarchi-mco1

This project includes a **seed data generator** that deterministically produces receipt data for benchmarking the implementations.

## Generating seed data

Run the generator from the `seed-data-generator/` directory. The same seed and arguments always produce the same dataset.

### Linux / macOS

```bash
cd seed-data-generator

cargo run -- --seed 314159 --min 1000000 --max 1000000 --start-date 2016-01-01 --output 01_MILLION.txt

cargo run -- --seed 314159 --min 5000000 --max 5000000 --start-date 2016-01-01 --output 05_MILLION.txt

cargo run -- --seed 314159 --min 10000000 --max 10000000 --start-date 2016-01-01 --output 10_MILLION.txt
```

### Windows (PowerShell)

```powershell
cd seed-data-generator

cargo run -- --seed 314159 --min 1000000 --max 1000000 --start-date 2016-01-01 --output 01_MILLION.txt

cargo run -- --seed 314159 --min 5000000 --max 5000000 --start-date 2016-01-01 --output 05_MILLION.txt

cargo run -- --seed 314159 --min 10000000 --max 10000000 --start-date 2016-01-01 --output 10_MILLION.txt
```

That's it. The generator writes `01_MILLION.txt`, `05_MILLION.txt`, and `10_MILLION.txt` to the current directory.

## Running an implementation

Each implementation lives in its own `<lang>-impl/` directory and expects the generated data in `<lang>-impl/data/`.

For more info, go to the implementation's folder and read its README — for example, [`rust-impl/`](rust-impl/).
