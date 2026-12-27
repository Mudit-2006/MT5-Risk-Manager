# MT5 Risk Manager

A read-only Expert Advisor for MetaTrader 5 desktop. Preview a market entry on the chart symbol, including broker-specific gold symbols such as XAUUSD.m. The panel updates every second. It never sends trades, sets stops or changes existing positions.

**Status** · Source preview. Portable math tests pass. MetaEditor compilation and broker integration still need verification. MIT license.

## First run on Windows

1. Extract the ZIP. In MT5 desktop sign in to a demo account. Choose File → Open Data Folder → MQL5 → Experts. Create a folder called RiskManager.
2. Copy RiskManager.mq5 and RiskMath.mqh into that folder together. Press F4 in MT5 and open RiskManager.mq5 in MetaEditor. Press F7 to compile. Check the Errors tab before continuing.
3. In MT5 open Navigator (Ctrl+N), right-click Expert Advisors and select Refresh. Open a fresh chart for your broker's gold symbol. Attaching another EA to an existing EA's chart can displace it.
4. Drag RiskManager onto the fresh chart. Leave automated trading disabled for this EA. No DLLs or web permissions are needed.
5. In Inputs choose the side and enter a stop price. Press OK. Read the top left of the chart. With the chart focused, F7 in MT5 reopens EA properties. Recheck all inputs whenever changing symbols.

| Input | Meaning |
| --- | --- |
| Side | PlanBuy uses Ask for entry. PlanSell uses Bid. |
| Basis | Equity includes floating P/L. Balance uses booked funds. |
| RiskPercent | Percentage of the chosen base for one hypothetical trade. 0.50 means half a percent, an example only. |
| StopPrice | Absolute price in chart units. Zero leaves the panel inactive. Use a valid price increment below Bid for buys or above Ask for sells. Respect the broker's minimum distance. |
| CostsPerLot | Optional extra round-trip cost per lot in account currency. Zero excludes additional costs. Avoid counting the quoted spread twice. |
| MaxQuoteAgeSeconds | Hide results if the quote differs from estimated server time by more than this many seconds. Default 60. |

## Worked example for XAUUSD

Suppose a USD demo account has $10,000 equity and a 0.50% budget ($50). With Ask 2400, Bid 2399.80 and a buy stop-loss price of 2395, assume the broker estimates a $500 loss per lot. At a 0.01 lot step, $50 / $500 gives **0.10 lots**. Add $7 per lot of costs and the preview falls to **0.09 lots**, with $45.63 estimated loss. These are hypothetical prices and contract terms.

The EA calls [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit) at minimum volume, scales the loss per lot, adds costs and rounds down using [broker volume settings](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants). It checks loss again at the resulting size. If minimum volume exceeds the budget it shows no size. It also hides the result when estimated margin exceeds free margin. It does not search for a smaller margin-compatible size.

## Limits

The display uses account currency, which may differ from the symbol's quote currency. [OrderCalcMargin](https://www.mql5.com/en/docs/trading/ordercalcmargin) estimates margin in isolation. The preview does not check total exposure, directional volume limits, market permissions or order acceptance. Costs must be supplied manually. Gaps, slippage, swaps, conversion rates and fees can change the actual loss. No loss limit is enforced. Other programs writing chart comments can overwrite the panel.

See [verification](TESTING.md) and [publishing](GITHUB.md). For issues, include the terminal build, symbol specifications, test inputs and expected versus observed results. Remove account identifiers first.
