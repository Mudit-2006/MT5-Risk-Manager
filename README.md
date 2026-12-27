# MT5 Risk Manager

**2.0.0-beta.2 · Read-only Expert Advisor for MetaTrader 5 desktop · MIT**

Preview a position size from a stop price, see how much of a cash budget it uses and compare current account risk with your own thresholds. The panel runs on a chart with Algo Trading disabled. It cannot place orders, change positions or enforce limits.

[Install](INSTALLATION.md) · [User manual](docs/USER_MANUAL.md) · [Test results](docs/RESULTS.md) · [Release notes](CHANGELOG.md) · [Contribute](CONTRIBUTING.md)

**Demo testing only.** The source compiled in MetaEditor build 6416 and ran through offline fixture checks. Connected demo accounts, broker-specific calculations and real cash movements still need verification.

<img src="assets/calculator.png" alt="Dark MT5 calculator showing a fictional 0.24 lot buy with a 49.68 USD estimated loss against a 50 USD budget" width="560">

Native MT5 capture using fictional inputs on the offline RM2Demo chart. [Gujarati calculator](assets/gujarati.png) · [Hindi statistics](assets/hindi.png)

## First calculation

1. Copy `RiskManager.mq5`, `RiskMath.mqh` and the complete `Include` folder together to a **new** folder under `MQL5/Experts`. Open the MQ5 in MetaEditor and press **F7**. Follow the [installation checks](INSTALLATION.md).
2. Attach the EA to a fresh **demo** chart. Open **Calculator**. Choose Buy or Sell and the risk mode. Zero stop leaves the account monitor running without a size.
3. Enter the absolute stop and press Enter. For a buy it must be below Bid, for a sell above Ask. Check the tick grid and stop distance in the broker's symbol specification.
4. Set an absolute TP, or leave TP at zero and enter a desired net reward in R. Compare size, estimated loss, margin and reward with an independent calculation using the same quote.
5. Set round-trip costs, warning limits and exact Market Watch names in **F7 → Inputs** on the chart. Chart edits are temporary. [Full settings guide](docs/USER_MANUAL.md)

## What changed

| Capability | v1 | Supplied beta.1 | beta.2 |
| --- | --- | --- | --- |
| Chart-symbol sizing | Percent, equity or balance | Same plus manual TP | Also fixed cash, automatic TP and directional volume cap |
| Costs and margin | Manual cost, margin check | Same | Final loss check, margin and additional trading-mode checks |
| Account results | — | Today | Day, Monday week, month and available history |
| Drawdown | — | Session peak | Local persistent peak, funding adjustment and worst sample |
| Exposure | — | — | Used margin, positions, missing stops and chart-side lots including orders |
| Quotes | Chart | Three extra | Six extra, age checks and broker sessions |
| Interface | Chart comment | Dark/light panel, English/Hindi | Editable, draggable, collapsible, scaled, plus Gujarati |
| Reports | — | Snapshot | Four CSV rows with booked cash and exit-deal statistics |

## Worked examples

These are fictional contracts and budgets. Contract size, prices and currency conversion vary by broker.

**Gold, XAUUSD.m.** USD 10,000 equity at 0.50% gives USD 50. Ask 2400.00 and Bid 2399.80 with SL 2395.00 imply a USD 500 loss per lot if each price unit moves USD 100 per lot. With 0.01 volume steps the size is 0.10 lots. Add USD 7 per lot in costs and it falls to **0.09 lots**, estimated loss **USD 45.63**. At TP 2410 the gross gain is USD 90, net USD 89.37, or 1.96 R. A requested 2 R implies TP 2410.21 on a 0.01 grid under these assumptions.

**EURUSD buy.** With Ask 1.08420, stop 1.08220 and 100,000 units per lot, a 0.00200 move costs USD 200 per lot. A USD 50 budget and USD 7 per lot costs give 0.24 lots and USD 49.68 estimated loss. At 1.08820 net reward is USD 94.32. Margin depends on the account.

The terminal's [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit) supplies account-currency estimates. The EA rounds down to the [broker volume grid](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants) and checks the final loss again. [OrderCalcMargin](https://www.mql5.com/en/docs/trading/ordercalcmargin) estimates a standalone order. Existing hedges, netting and pending orders can change the margin actually required.

## Instruments and limits

The code uses the chart's native symbol, including prefixes or suffixes. FX pairs such as EURUSD, GBPUSD and USDJPY, gold and index CFDs are candidates when the terminal supplies a valid tick, volume rules and profit/margin estimates. The portable tests use fictional contracts. No broker or instrument is certified. Negative prices, missing conversions and unsuitable specifications can prevent a preview.

- The account monitor samples about once per second. A missing tick, disconnect, gap or rapid move can change or hide results. A displayed trading session is a schedule.
- Alerts use booked results or current samples. A daily loss threshold excludes open P/L. Deposits and withdrawals depend on the broker's deal classification. Read the [calculation rules](docs/USER_MANUAL.md).
- The maximum drawdown covers samples recorded locally. It cannot recover intraday extremes missed while offline.
- Keep CSV reports and local peak files private. No credentials, network calls, analytics, DLLs or automatic execution are required.

## FAQ and troubleshooting

**Why is there no size?** Check quote age, Buy/Sell, a nonzero SL on the tick grid, TP direction and minimum distance. A minimum lot that exceeds the budget, unavailable conversion, exhausted volume limit or insufficient margin blocks the result.

**Can I enter a cash amount in another currency?** Use the deposit currency shown in the panel. The terminal converts the instrument estimate. Costs use the same account currency.

**Why are some statistics blank?** A dash means missing data or an undefined ratio. Profit factor needs a losing exit. Check account history and the broker clock. Empty history cannot establish the funding baseline.

**Why is a watch symbol stale?** Select the exact spelling in Market Watch, check market hours and the computer clock. A spread is quoted in broker points. [More troubleshooting](INSTALLATION.md)

**Can an alert prevent a loss?** No. This is an informational planning tool. Execution prices, slippage, fees, gaps, swaps, leverage and currency movements can make actual losses exceed estimates. Test independently before considering real funds. Nothing here is financial advice.

## Project

Maintained by Mudit-2006. [Repository](https://github.com/Mudit-2006/MT5-Risk-Manager) · [Audit](docs/AUDIT.md) · [Testing](TESTING.md) · [Roadmap](ROADMAP.md) · [Security](SECURITY.md) · [MIT license](LICENSE)

A useful first contribution is a reproducible demo discrepancy with fictional numbers, a translation correction or a regression test. Please read the [contribution guide](CONTRIBUTING.md) and [community guidelines](CODE_OF_CONDUCT.md).
