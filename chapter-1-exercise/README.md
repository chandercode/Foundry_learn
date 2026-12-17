# CSV Balance Processor

This command-line program reads wallet addresses and balances from a CSV file,
then writes only the wallets with positive balances to another CSV file.
Zero-balance wallets are excluded. Addresses and balance text are preserved in
the output.

## Project structure

```text
chapter-1-exercise/
├── balances.csv
├── filter_balances.py
├── filtered_balances.csv
├── README.md
└── test_filter_balances.py
```

## Requirements

- Python 3.8 or newer
- No third-party packages

## Run the program

From this directory, run:

```shell
python filter_balances.py balances.csv filtered_balances.csv
```

The input and output paths are command-line arguments. The program validates
the CSV headers and balances, reports missing files or invalid data to the
terminal, and exits with a non-zero status on errors.

## Example

Input (`balances.csv`):

```csv
address,balance
0x1111111111111111111111111111111111111111,2.5
0x2222222222222222222222222222222222222222,0
0x3333333333333333333333333333333333333333,1.75
0x4444444444444444444444444444444444444444,0
0x5555555555555555555555555555555555555555,5.0
```

Output (`filtered_balances.csv`):

```csv
address,balance
0x1111111111111111111111111111111111111111,2.5
0x3333333333333333333333333333333333333333,1.75
0x5555555555555555555555555555555555555555,5.0
```

## Run the tests

From this directory, run:

```shell
python -m unittest -v
```

The tests cover positive and zero balances, zero-only input, a headers-only
file, missing input, invalid balance values, and very small positive balances.
