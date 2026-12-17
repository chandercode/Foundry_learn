import argparse
import csv
import sys
from decimal import Decimal, InvalidOperation


def read_positive_balances(input_path):
    wallets = []

    with open(input_path, "r", encoding="utf-8-sig", newline="") as input_file:
        reader = csv.DictReader(input_file, strict=True)
        fieldnames = reader.fieldnames

        if not fieldnames:
            raise ValueError("input CSV is empty; expected address and balance headers")
        if len(fieldnames) != len(set(fieldnames)):
            raise ValueError("input CSV contains duplicate headers")
        if "address" not in fieldnames or "balance" not in fieldnames:
            raise ValueError("input CSV must contain address and balance headers")

        for line_number, row in enumerate(reader, start=2):
            if None in row:
                raise ValueError(f"line {line_number} has more values than headers")

            address = row.get("address")
            balance_text = row.get("balance")
            if not address or not address.strip() or balance_text is None:
                raise ValueError(f"line {line_number} is missing an address or balance")

            try:
                balance = Decimal(balance_text.strip())
            except InvalidOperation as error:
                raise ValueError(f"line {line_number} has an invalid balance") from error

            if not balance.is_finite() or balance < 0:
                raise ValueError(f"line {line_number} has an invalid balance")

            if balance != 0:
                wallets.append({"address": address, "balance": balance_text})

    return wallets


def process_csv(input_path, output_path):
    wallets = read_positive_balances(input_path)

    with open(output_path, "w", encoding="utf-8", newline="") as output_file:
        writer = csv.DictWriter(output_file, fieldnames=["address", "balance"])
        writer.writeheader()
        writer.writerows(wallets)

    return len(wallets)


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Write wallets with positive balances to a new CSV file."
    )
    parser.add_argument("input_csv", help="path to the input CSV file")
    parser.add_argument("output_csv", help="path for the filtered output CSV file")
    arguments = parser.parse_args(argv)

    try:
        wallet_count = process_csv(arguments.input_csv, arguments.output_csv)
    except (OSError, UnicodeError, csv.Error, ValueError) as error:
        print(f"Error: {error}", file=sys.stderr)
        return 1

    print(f"Wrote {wallet_count} wallet(s) to {arguments.output_csv}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
