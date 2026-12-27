"""Validate only the synthetic export produced by NativeChecks.mq5."""
import csv
import sys
from pathlib import Path

FIELDS = """broker_time window currency balance equity floating_pl booked_net peak_adjusted
dd_pct max_dd_pct symbol spread_points positions missing_sl margin_used exit_deals
wins losses win_rate_pct profit_factor avg_win avg_loss payoff ending_loss_streak""".split()


def verify(path):
    with Path(path).open(encoding="utf-8-sig", newline="") as stream:
        records = list(csv.reader(stream, strict=True))
    assert len(records) == 5 and records[0] == FIELDS
    for index, window in enumerate(["day", "week", "month", "all"]):
        values = records[index + 1]
        assert len(values) == 24
        row = dict(zip(FIELDS, values))
        assert row["window"] == window and row["broker_time"] == "2026.03.03 12:00:00"
        assert row["currency"] == "ccy:USD" and row["symbol"] in ("symbol:EURUSD", "symbol:RM2Demo")
        today = index == 0
        amounts = [9998, 10000, 2, 50 if today else -2, 10200, 100 * 200 / 10200, 3,
                   10, 1, 0, 120, 2 if today else 3, 1, 1 if today else 2,
                   50 if today else 100 / 3, 85 / (32 if today else 84), 85,
                   -32 if today else -42, 85 / (32 if today else 42), 1]
        numeric = [key for key in FIELDS if key not in ("window", "broker_time", "currency", "symbol")]
        assert len(amounts) == len(numeric)
        for key, expected in zip(numeric, amounts):
            assert abs(float(row[key]) - expected) <= 0.00005001, (window, key)
    print("Passed 4 native CSV rows, 24 columns each")


if __name__ == "__main__":
    verify(sys.argv[1])
