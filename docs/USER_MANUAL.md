# User manual · 2.0.0-beta.2

[Installation](../INSTALLATION.md) · [Demo checklist](../TESTING.md) · [Worked examples](../README.md)

## Find your way around

The top strip shows equity, floating P/L in account currency and drawdown. Green and red mark gains and losses. Orange flags missing data or warnings. A dash means no reliable value or an undefined statistic. A zero is a reading.

Select a section to open it. Select it again to collapse the detail area. Use **−** to minimize and **+** to restore. Drag the teal square at the upper left and release it. The layout adapts to chart size and terminal DPI. Monitoring continues while collapsed or minimized.

| Section | Use |
| --- | --- |
| Overview | Check balance, used and free margin, booked results and account mode against the terminal. The clock is broker time. |
| Calculator | Change side, risk mode and account base with buttons. Press Enter after a field edit. Reset returns to the saved position inputs. |
| Drawdown | Inspect adjusted peak, current and worst sampled percentage, threshold and cumulative funding. |
| Exposure | See current position and order counts, missing stops, and chart-symbol Buy/Sell volume including pending orders. Use arrows for four open positions at a time. Each line shows symbol, direction, lots and position profit. An exclamation mark means no SL. |
| Markets | Read chart and watch quotes, spread in points and broker session. Orange indicates stale prices or a spread at the configured threshold. |
| Statistics | Select Today, Week, Month or All history. Results cover the account across symbols. |
| Alerts | Compare the current reading with each enabled threshold. Use F7 to adjust thresholds and popups. |
| Settings | Cycle language and theme, inspect cost and quote settings. Use F7 for persistent inputs. |

Chart changes are temporary. Reloading, changing properties, switching symbols or changing timeframes can reset chart edits, alert latches and the active view. Recheck the symbol and all prices after a change. Numeric fields use a decimal point and up to eight fractional digits. A malformed edit invalidates the plan and can display −1 until you correct or reset it.

## Inputs

| Name | Default | Meaning |
| --- | --- | --- |
| Side | PlanBuy | Buy uses Ask for entry. PlanSell uses Bid. |
| Basis | UseEquity | UseBalance switches to booked funds. The chosen base also caps an absolute cash budget. |
| Mode | PercentRisk | CashRisk uses RiskCash. Switching mode reloads that mode's configured amount. |
| RiskPercent | 0.50 | Percent of the base, greater than zero through 100. |
| RiskCash | 50 | Fixed positive amount in deposit currency. |
| StopPrice | 0 | Required absolute price for sizing. Buy SL below Bid, sell SL above Ask. |
| TargetPrice | 0 | Positive TP takes priority. Buy TP above entry, sell TP below entry. |
| TargetR | 0 | When TargetPrice is zero, a positive multiple requests an automatic target. Both zero disables reward. |
| CostsPerLot | 0 | Extra round-trip commission and charges per lot in deposit currency. Avoid counting spread twice. |
| MaxQuoteAgeSeconds | 60 | Maximum absolute difference between the tick time and estimated broker time. |
| DailyLossCash, WeeklyLossCash, MonthlyLossCash | 0 | Positive account-currency thresholds for net booked losses over each window. |
| DrawdownLimitPct | 0 | Current sampled drawdown in percent. |
| SpreadLimitPoints | 0 | Broker points, chart symbol notifications only. Watch rows also change color. |
| LossStreakLimit | 0 | Consecutive negative exit deals in all available history. |
| PopupAlerts | false | Show a terminal popup in addition to the Experts log on a new breach. |
| Language | EnglishUI | HindiUI and GujaratiUI translate the panel. Symbols, numeric formats, common trading abbreviations, EA inputs and CSV keys stay in Latin script. |
| Theme | DarkUI | LightUI is available in Settings or F7. |
| Watchlist | empty | Up to six distinct comma-separated Market Watch names, excluding the chart. Example on gold, `EURUSD.m,GBPUSD.m,USDJPY.m`. Use the broker's actual names. |

Defaults are examples. Zero disables each threshold independently. Negative thresholds, invalid costs, invalid age and malformed lists prevent startup.

## Sizing and reward

1. Read the latest bid and ask. Hide the estimate if the terminal disconnects, the quote is stale, either price is invalid or the spread is negative. Quote age depends on [estimated server time](https://www.mql5.com/en/docs/dateandtime/timetradeserver) and the workstation clock.
2. Check broker market direction and SL/TP permissions, tick alignment and minimum distance from the closing side of the spread. Some exchange instruments do not support attached stops.
3. Compute the cash budget. At minimum volume obtain the stop loss with [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit). Divide the absolute loss by minimum volume and add the extra per-lot cost. This assumes roughly linear scaling with volume.
4. Divide budget by per-lot loss. Cap by maximum lot size and any remaining [directional volume allowance](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants), then round down on the broker's minimum-plus-step grid. The cap counts same-side positions and pending orders. Opposite positions do not give extra capacity. An invalid grid or too-small budget suppresses sizing.
5. Reprice at final size. A strictly over-budget result is rejected, including small numerical excesses. At an exact boundary this can reduce size by one increment. Check the [standalone margin estimate](https://www.mql5.com/en/docs/trading/ordercalcmargin) against free margin. Insufficient margin hides the plan. There is no search for a smaller margin-compatible size.
6. Estimated loss includes costs. Net reward equals gross terminal profit at TP less those costs. R equals net reward divided by estimated loss. A close TP can produce a negative net reward. Automatic TP targets a gross amount of desired R times estimated loss plus costs. The solver rounds outward to a tick, respects distance, reprices and rejects unverified targets after at most 12 attempts. Rounded targets can exceed the requested R.

Existing netting positions may be reduced or reversed by a hypothetical order. The plan evaluates a standalone entry. It cannot model fills, enforce a stop, validate exchange price bands, account for every commission schedule or guarantee order acceptance.

## Booked results and statistics

The monitor reads [server-time history](https://www.mql5.com/en/docs/trading/historyselect). Day starts at broker midnight, week at Monday 00:00 and month on the first. All means all deals the broker returned. It refreshes on trade events, balance or credit changes, rollover, reconnect, export and roughly every five minutes. Failed reads retry about every five seconds. Empty or unreadable history disables these readings and CSV export. A broker can return an incomplete history without reporting an error.

The [deal classification](https://www.mql5.com/en/docs/constants/tradingconstants/dealproperties) matters.

- **Booked net** sums profit, commission, swap and fee for BUY/SELL deals, including opening charges, plus separate commission, daily commission, monthly commission and charge records. Funding is excluded. Agent commissions, corrections, taxes, dividends, interest and canceled trades are outside this metric. Reconcile unusual postings with the broker statement.
- **Exit statistics** use each OUT, INOUT or OUT_BY trade deal's own net fields. Partial closes count separately. A reversal counts once. Opening and separately booked charges are included only in booked totals. These statistics can differ from full position round trips.
- **Win rate** divides profitable exits by all exits, including break-even. **Profit factor** divides summed winning amounts by absolute losing amounts. **Payoff** divides average winning size by average losing magnitude. It describes historical outcomes. The original planned stop and planned R cannot be recovered reliably. Average loss displays a minus sign.
- **Loss streak** counts negative exit deals at the end of the selected window. A flat or winning exit resets it. Non-exit records leave it alone. Alerts use the all-history streak.

## Funding, drawdown and persistence

The first valid positive equity sample establishes the peak. Current drawdown equals 100 × (peak − equity) / peak, floored at zero. New highs replace the peak. Worst drawdown retains the largest observed percentage. Negative equity can produce more than 100%.

Balance, credit and bonus postings are treated as external funding. On a transfer, infer pre-transfer equity by subtracting net new funding from current equity. For positive values, take the greater of the prior peak and pre-transfer equity, then multiply by post-transfer equity divided by pre-transfer equity. This preserves the pre-transfer percentage. A peak of 10,000 and equity of 9,700 show 3%. Depositing 9,700 gives peak 20,000 and equity 19,400, still 3%. A complete withdrawal to zero suspends the reading. Fresh positive capital can restart the peak while retaining the worst observation.

Several transfers between samples are combined. Market moves during a gap cannot be ordered precisely relative to transfers. A broker correction classified as balance can look like funding. Missed peaks and troughs are never reconstructed. This monitor does not implement a specific proprietary trading firm's reset or loss rules.

The EA stores two alternating state records in `MQL5/Files/RM2_<key>.bin`, scoped to terminal, server, account and currency. The filename uses a derived identifier. It is not encrypted. Each record includes peak, worst percentage, cumulative funding, balance plus credit, first history ticket, count and revision. File access is exclusive during a sample. An unreadable file, history shrink or changed first deal can disable drawdown. If booked capital changes before the new deal is visible, the EA suspends the sample until history catches up. A balance correction without a new posting may keep it suspended. Verify history first. To deliberately start over, remove all instances on that account, securely back up the matching file and move only that file out of Files. The next attach starts a new record. Avoid guessing which file belongs to an account.

## Quotes, alerts and export

Session state comes from [broker trading intervals](https://www.mql5.com/en/docs/marketinformation/symbolinfosessiontrade) in server time, including overnight sessions. Unknown means no schedule was found. Holidays, halts and special restrictions can differ. A fresh quote can exist outside normal hours. Spread equals (Ask − Bid) / point. A point can differ from a pip or trade tick.

Alerts fire once on reaching or exceeding an enabled limit, then rearm on a valid reading below it. Missing data suppresses notifications without rearming. A new calendar window rearms its own loss alert. Latches belong to one EA instance. Reattaching or running multiple copies can produce additional alerts. No enforcement occurs. The monitor can miss short events.

**Export CSV** refreshes the account and writes a new UTF-8 `RiskReport_*.csv` in the local [terminal file sandbox](https://www.mql5.com/en/docs/files/fileopen). Each row repeats the snapshot for one of day, week, month and all. Do not sum overlapping rows. `NA` marks unavailable or undefined metrics. Currency and symbol cells carry text prefixes. Financial figures, server time and the instrument are sensitive even without a login. Keep all exports private.
