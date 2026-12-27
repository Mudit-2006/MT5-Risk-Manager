# Engineering audit · 27 December 2026

## Baseline and scope

The supplied workspace was a seven-file snapshot without Git metadata. All seven blobs matched [8ec9c1d](https://github.com/Mudit-2006/MT5-Risk-Manager/commit/8ec9c1d2f0f6ab8c657173a8d6d8eeabac8b5f35) byte for byte. The original branch and Git history were retained. The beta.1 archive contained a project tree and a separate personal startup note. Its MIT license matched the repository. Work proceeded on `develop/v2.0.0-beta.2`. No release or public activity is implied by this audit.

Reviewed the source, math, tests, README, installation and publishing notes, license and beta.1 workflow and templates. Compiled both entry files with MetaEditor 6416. v1 produced zero errors and warnings. Beta.1 produced zero errors and one warning for a shadowed peak variable. The original portable runner failed its exact 0.10 assertion under the installed 32-bit MinGW default arithmetic and passed with SSE2. This was a compiler precision issue in the harness. Native and portable checks are tracked separately in [results](RESULTS.md).

## Findings and changes

| Area | Observed risk | Work in beta.2 |
| --- | --- | --- |
| Sizing | v1 and beta.1 use broker P/L and margin but lack an aggregate volume cap. Beta.1 checks TP direction and grid without the minimum gap. | Retained Ask/Bid entry, cost model, stop checks and final repricing. Added directional position and pending volume, trade flags, gap validation, fixed budgets and net-R targets. |
| Account | Beta.1 treats cash movements as changes in session equity performance and drops the peak on reload. | Track cumulative funding separately and scale a persistent per-account peak. Reject unreadable or shorter history for persistence. |
| Results | Daily trade-only net omits separate charges and has no performance windows. | Aggregate four windows from one selection. Show exit-deal and cash metrics separately. |
| Offline state | Beta.1 clears some alert latches on unknown inputs. A stale interval can make one breach alert twice. | Preserve latches across unknown readings and clear displayed plans on disconnect. |
| Chart ownership | v1 overwrites chart comments. Beta.1 reserves a static prefix, assumes fixed geometry, queries objects and rewrites every row each second. | Use an instance namespace, cached properties, bounded controls, DPI scaling, chart events and explicit teardown. |
| Reports | Beta.1 checks file creation and column count but has limited field validation and no content assertions. | Reject broker text containing delimiters, quotes or line breaks. Use prefixed text cells, check each write and compare native fixture values across all 24 columns. |
| Maintenance | Beta runner extracts text between fragile offsets. Native compile and UI were unverified. | Retain shared header checks, compile whole calculation modules where possible, test native fixture states, add a Windows runner and document the remaining gaps. |

## Module boundaries

`RiskManager.mq5` owns timer and chart events. Local includes are resolved from its folder. `RiskMath.mqh` remains at the root to preserve the original standalone test workflow. `Include/Settings.mqh` defines inputs. `RiskCalculator.mqh` owns broker pricing and validation. `AccountMonitor.mqh` samples account and position properties, `Statistics.mqh` aggregates history, and `DrawdownManager.mqh` owns local records. `MarketMonitor.mqh` reads quotes and sessions. `AlertManager.mqh` holds warning state, `ReportExporter.mqh` writes explicit snapshots, and `Dashboard.mqh` and `Languages.mqh` render the native controls.

## Performance and reliability

- A one-second timer avoids per-tick layout work. A stable redraw updates changed label values only. The native fixture verifies repeated paints and object counts for all eight sections, three locales and two palettes.
- Quotes are bounded to seven symbols. Position storage grows with open positions. Directional limits require a pass over current positions and orders. The dashboard paginates positions. No persistent tick or historical deal array is kept by the EA.
- A chronological history scan is linear in returned deals and allocates the terminal's [history selection](https://www.mql5.com/en/docs/trading/historyselect). It runs on invalidation or scheduled reconciliation. Bursts of trades on large accounts can still delay the timer. Profile real large demo histories before promising latency. No CPU or memory benchmark is claimed.
- Peak storage uses an exclusive local file and two revision-marked records. Alternation reduces the chance of losing both on interruption. It provides no tamper protection. A broker can silently omit history. Multiple charts can observe slightly different snapshots.
- Broker-dependent details follow [account properties](https://www.mql5.com/en/docs/constants/environment_state/accountinformation), [symbol rules](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants), [position enumeration](https://www.mql5.com/en/docs/trading/positiongetticket), [deal definitions](https://www.mql5.com/en/docs/constants/tradingconstants/dealproperties), [chart events](https://www.mql5.com/en/docs/event_handlers/onchartevent) and [terminal display DPI](https://www.mql5.com/en/docs/constants/environment_state/terminalstatus). See the [manual](USER_MANUAL.md) for pricing, session and margin references.

No order-sending, position-changing, external messaging, credential entry, telemetry or DLL interface was identified in the EA. Static patterns support review and cannot prove absence of every side effect.
