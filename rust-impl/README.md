# rust-impl

Rust implementation. It reads the generated seed data from `data/`.

## Prerequisites

You need the Rust toolchain (which includes Cargo). This crate uses the 2024 edition, so install Rust **1.85 or newer**.

**Linux / macOS**

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

**Windows**

Download and run [rustup-init.exe](https://win.rustup.rs).

After installing, restart your terminal (or run `source "$HOME/.cargo/env"` on Linux/macOS) and verify the install:

```bash
cargo --version
rustc --version
```

## Data

Copy the generated `01_MILLION.txt`, `05_MILLION.txt`, and `10_MILLION.txt` into `data/`. See the [root README](../README.md) for how to generate them.

## Run

From this directory:

```bash
cargo run --release
```

The first run automatically downloads the `chrono` dependency — no manual installation needed. Use `--release` so the benchmark numbers reflect optimized builds.
