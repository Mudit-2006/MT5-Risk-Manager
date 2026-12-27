# Verification record · 2.0.0-beta.2

Run locally on Windows, 27 December 2026. This record covers the development candidate. No hosted workflow or connected account result is claimed.

| Executed check | Observed result |
| --- | --- |
| MetaEditor 5 build 6416, `RiskManager.mq5` | 0 errors, 0 warnings |
| Same compiler, `tests/NativeChecks.mq5` | 0 errors, 0 warnings |
| Python 3.14.7 and MinGW g++ 6.3.0, C++17 with SSE2 | Source guards passed, 28 examples and 50,000 sizing scenarios passed |
| Production functions with simulated broker calls | 63 checks passed across synthetic gold, FX, index, account, history, session and alert cases |
| Fresh portable MT5 build 6416, EURUSD, no login | 136 native checks, 0 failures via `tests/run-native.ps1` |
| MT5 build 6416 custom RM2Demo chart with synthetic bars | 139 native checks, 0 failures with the three screenshot captures enabled |
| Python parsing the actual exported synthetic CSV | All four summary rows and 24 columns per row matched the fixture, including missing-stop count, fees, streaks and ratios |

The two native counts overlap. The captures add three checks to the same base script. Native checks exercise shared math, server-calendar arithmetic, invalid edits, session logic, funding adjustments, two-slot file persistence and reopening, missing data, alerts, cleanup, repeated paints, controller events, size calculations for display scaling and native CSV output. All eight sections were instantiated in all three languages and both themes. The screenshots use the real native renderer with injected fixture values. [English](../assets/calculator.png) · [Hindi](../assets/hindi.png) · [Gujarati](../assets/gujarati.png)

The initial empty portable terminal lacked a symbol specification. Adding an isolated EURUSD specification cache enabled the script. A chart without bars showed the terminal's waiting screen, so screenshots were taken on a synthetic custom chart. Neither the cache nor a user account is included.

## Still unverified

No login, live funds, real account statement, connected demo account, physical DPI change, actual mouse interaction or broker execution was used. Currency conversion, permissions, stop levels, preflight margin, history synchronization, live transfers, real netting and hedging positions, missed ticks, midnight rollover, popup behavior, chart coexistence and resource usage under load still require [demo acceptance](../TESTING.md). Text review by native Hindi and Gujarati speakers remains welcome. A successful compilation cannot establish trading safety.
