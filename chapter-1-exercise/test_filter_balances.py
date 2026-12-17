import csv
import io
import tempfile
import unittest
from contextlib import redirect_stderr
from pathlib import Path

from filter_balances import main, process_csv


class FilterBalancesTests(unittest.TestCase):
    def setUp(self):
        self.temporary_directory = tempfile.TemporaryDirectory()
        self.directory = Path(self.temporary_directory.name)
        self.input_path = self.directory / "input.csv"
        self.output_path = self.directory / "output.csv"

    def tearDown(self):
        self.temporary_directory.cleanup()

    def write_input(self, contents):
        self.input_path.write_text(contents, encoding="utf-8", newline="")

    def read_output(self):
        with self.output_path.open(encoding="utf-8", newline="") as output_file:
            return list(csv.DictReader(output_file))

    def test_keeps_positive_balances_and_excludes_zero(self):
        self.write_input(
            "address,balance\n"
            "0xaaa,2.5\n"
            "0xbbb,0\n"
            "0xccc,1.75\n"
        )

        self.assertEqual(process_csv(self.input_path, self.output_path), 2)
        self.assertEqual(
            self.read_output(),
            [
                {"address": "0xaaa", "balance": "2.5"},
                {"address": "0xccc", "balance": "1.75"},
            ],
        )

    def test_only_zero_balances_produces_headers(self):
        self.write_input("address,balance\n0xaaa,0\n0xbbb,0.0\n")

        self.assertEqual(process_csv(self.input_path, self.output_path), 0)
        self.assertEqual(self.read_output(), [])
        self.assertEqual(
            self.output_path.read_text(encoding="utf-8"),
            "address,balance\n",
        )

    def test_headers_only_input_produces_headers(self):
        self.write_input("address,balance\n")

        self.assertEqual(process_csv(self.input_path, self.output_path), 0)
        self.assertEqual(self.read_output(), [])
        self.assertEqual(
            self.output_path.read_text(encoding="utf-8"),
            "address,balance\n",
        )

    def test_preserves_a_very_small_positive_balance(self):
        self.write_input("address,balance\n0xaaa,0.00000000000000000001\n")

        self.assertEqual(process_csv(self.input_path, self.output_path), 1)
        self.assertEqual(
            self.read_output(),
            [{"address": "0xaaa", "balance": "0.00000000000000000001"}],
        )

    def test_missing_input_is_reported_without_creating_output(self):
        error_output = io.StringIO()

        with redirect_stderr(error_output):
            result = main([str(self.input_path), str(self.output_path)])

        self.assertEqual(result, 1)
        self.assertIn("Error:", error_output.getvalue())
        self.assertFalse(self.output_path.exists())

    def test_invalid_balance_is_reported_without_writing_output(self):
        self.write_input("address,balance\n0xaaa,not-a-number\n")
        error_output = io.StringIO()

        with redirect_stderr(error_output):
            result = main([str(self.input_path), str(self.output_path)])

        self.assertEqual(result, 1)
        self.assertIn("invalid balance", error_output.getvalue())
        self.assertFalse(self.output_path.exists())


if __name__ == "__main__":
    unittest.main()
