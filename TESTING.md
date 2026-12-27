# Verification

## Portable math tests

From the repository root with a C++17 compiler, run

    g++ -std=c++17 -Wall -Wextra tests/risk.cpp -o riskcheck
    ./riskcheck

Expected output is "Passed 16 examples and 50000 sizing scenarios". The runner includes the same RiskMath.mqh used by MT5 with C++ equivalents for MQL numeric helpers. It checks valid and invalid stops, budget, volume bounds, cost and rounding. It does not emulate terminal APIs or guarantee identical floating-point rounding in MT5.

## Demo terminal checklist

Record the MT5 build and symbol settings. Use a separate demo chart and a live quote. No orders are needed.

- [ ] Compile in MetaEditor with no errors. Review any warnings.
- [ ] Attach with default settings. Expect a prompt for StopPrice.
- [ ] Set a valid buy stop below Bid. Check current Ask, currency and selected account base. Compare the budget with base times percentage divided by 100.
- [ ] Choose a sell stop above Ask. Confirm entry follows Bid. A sell stop below Bid must hide the previous result.
- [ ] Use an off-grid price and then a zero risk percentage. Both should block sizing.
- [ ] Reduce risk until the minimum lot exceeds budget. Expect no size.
- [ ] Compare against an independent demo calculation using the broker's contract size. At a fixed quote, higher added cost must never increase size.
- [ ] Disconnect the demo terminal. Confirm any previous size clears. Reconnect and wait for a fresh tick.
- [ ] Remove the EA. Check that the chart comment clears and the EA created no trades.
