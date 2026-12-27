# How to verify a build

[Recorded results](docs/RESULTS.md) · [Installation](INSTALLATION.md) · [Calculation rules](docs/USER_MANUAL.md)

## Portable automation

From the project root, use Python 3.9 or newer and a C++17 g++ compiler on PATH. No Python packages are required.

```sh
python tests/check.py
```

Use `python3` if needed. The runner compiles the same math header and selected production functions with test doubles in `tests/broker.stub`. Warnings are errors. On legacy x86 MinGW it uses SSE2 to avoid extended intermediate precision. GitHub Actions runs this test and the package check. Test doubles supply fictional contracts, history, positions, conversion rates, free margin and leverage.

The suite checks up to 50,000 sizing combinations, permitted direction, min/max/step, directional volume caps, target price and R, bad prices and funds, insufficient margin, stale ticks, reversal and partial-exit classification, session spans, ledger windows, funding, netting and hedging examples, missing properties and alert rearming. Compiling C++ does not validate MQL5 syntax or a broker's contract.

## Windows native compilation

Open the installed MQ5 in MetaEditor and press F7. Verify the Errors pane and the updated EX5. For a repeatable workspace compile use PowerShell 7 and edit the installation path below. The helper checks the English-language summary and saves a new local log under `.build`.

```powershell
.\tests\compile.ps1 -Editor 'C:\Program Files\MetaTrader 5\MetaEditor64.exe'
```

If the compiler uses a different language, inspect the log directly. For a release, record the build, errors, warnings and tested revision.

## Offline native test

Use a local MT5 installation and an existing instrument-specification cache containing EURUSD. In the terminal data folder, locate `bases\<broker-server>\symbols\symbols-0.dat`. Keep that file private. Use PowerShell 7 with Python on PATH. Replace the example paths with the installed executable and the symbol specification cache.

```powershell
.\tests\run-native.ps1 -Editor 'C:\Program Files\MetaTrader 5\MetaEditor64.exe' -Terminal 'C:\Program Files\MetaTrader 5\terminal64.exe' -Symbols 'C:\Example\symbols-0.dat'
```

The helper compiles the EA and test script. It creates a fresh `.build/native-…` directory, copies the terminal executable, compiled test script and specified symbol cache, then starts that copy in [portable mode](https://www.metatrader5.com/en/terminal/help/start_advanced/start) with trading and DLL imports disabled. The script refuses a login or connected terminal. All balances, deals and quotes are fictional. The test runs without a broker connection. MT5 itself can perform its normal platform update or discovery checks. Allow disk space for the terminal's generated files.

Expect a successful RM2 checks line with zero failures and the four-row CSV check. A timeout, skipped test, missing cache, compiler warning or absent report is a failure. The helper stops only its own test process on timeout. The temporary folder remains local for inspection. Remove that test folder after its terminal exits. Never upload it. To check an existing **synthetic** fixture report independently use `python tests/check_csv.py "path-to-fixture.csv"`.

The optional `RM_CAPTURE_FIXTURE` compilation flag enables three ChartScreenShot checks. Use only on a disposable offline chart containing synthetic bars. The repository screenshots used a local custom RM2Demo symbol cloned from EURUSD specifications and populated with artificial bars. The script asks the native renderer for an 840 × 777 image at a fixed layout scale. Ordinary native checks do not generate screenshots.

## Connected demo acceptance matrix

All boxes here are **manual and pending** until recorded for the revision. Use existing demo positions or synthetic data. Do not open orders, move funds, change real stops or incur losses for testing. Record build, date, input values, expected and observed figures using fictionalized data. Compare at the same quote.

- [ ] Install from a clean ZIP with Algo Trading and DLLs disabled. Check startup with no SL, account switching and clean removal. Confirm no order requests or position changes and unrelated chart objects remain.
- [ ] Compare two brokers if available, netting and hedging, different account currencies and leverage. Check equity versus balance and fixed versus percentage. With unchanged quotes, higher costs must never increase the lot size.
- [ ] Test EURUSD, GBPUSD, USDJPY, XAUUSD with a suffix and an index where tick size differs from point. Record bid, ask, tick, contract size, minimum, maximum, step and direction cap. Independently recompute the examples in the [README](README.md) with matching fictional specs.
- [ ] Check buys and sells, exact minimum gap, one tick inside it, a crossed quote, off-grid and negative prices, zero funds, zero or excessive percent, a budget below minimum lot, very wide spreads and extreme values. No stale size should survive an invalid input.
- [ ] Check manual TP against net R, then TP zero with a target multiple. Compare actual net reward with the request after tick rounding. Try both zero, a losing net target after fees and an invalid TP.
- [ ] Compare a simple isolated margin calculation at two leverages. Use a synthetic insufficient-margin case. Verify same-side outstanding orders and positions reduce remaining allowance. Compare opposite positions in netting and hedging. Confirm Buy/Sell rows, position paging, used margin and missing stops.
- [ ] Reconcile entry commission, swap, exit and separately posted charges, partial closes, reversals, break-even and all-winning/all-losing histories. Verify win rate, payoff, profit factor and exit streak definitions. Compare day, Monday and month rollover at broker midnight including a Sunday month start.
- [ ] Check known deposit and withdrawal records. A proportional transfer should preserve percentage drawdown. Restart and reattach to verify the local peak. Check different accounts stay isolated. Missing or truncated history and unavailable files must not silently reset the saved peak.
- [ ] Disconnect and reconnect. Verify old sizes disappear and offline export fails. Test stale, inactive, nonexistent and suffixed watch symbols, weekend closure, overnight sessions and a bad workstation clock in a test environment.
- [ ] Set a spread limit below the current reading on demo. Verify one notification per continuous breach and recovery before a repeat. Check stale → fresh without recovery, optional popups, calendar reset and zero-disabled alerts. Inspect other limits only with available history.
- [ ] Compare all 24 CSV columns with the panel and account history in four windows. Check `NA`, signs, decimal precision, UTF-8, zero denominators, repeated exports and denied write access.
- [ ] Check dark and light themes in all languages at 100%, 125%, 150% and 200% display scaling. Resize, drag, minimize, expand, collapse and edit rapidly. Watch long names, large figures, old value clearing and cleanup. Check for timer delays on large histories.

Use the [demo report template](.github/ISSUE_TEMPLATE/demo.md) to record redacted results. If data was unavailable mark the case untested.
