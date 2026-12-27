# Release notes

## 2.0.0-beta.2 · local source candidate · 27 December 2026

**Status** — Windows native compile and offline synthetic checks completed. Connected demo validation remains open. This candidate has no published tag or release.

### Added

- Fixed cash or percent sizing, equity and balance bases, explicit or calculated TP, commission-adjusted reward and R, symbol-side volume allowance and permission checks.
- Account-wide position table, missing-stop count, margin usage, daily, weekly and monthly booked-loss thresholds, ending loss streak and four performance windows.
- Funding-adjusted persistent equity peak and worst sampled drawdown per terminal account. A separate local report contains four summary rows with 24 columns.
- Editable chart calculator, repositioning, collapse and restore, display scaling, Gujarati, two themes and broker trading sessions for the chart and up to six watch names.
- Native fixture script and runner, portable regression suite, source guards, issue and PR templates, contributor and security policies, release checklist and maintainer plan.

### Corrected

- Enforce minimum TP distance and verify final estimates. Limit sizing by existing same-side positions and pending orders.
- Retain warning latches across unknown readings. Stop treating deposits and withdrawals as booked trading performance.
- Separate the panel's objects from unrelated chart objects. Avoid rebuilding a stable view on every timer. Remove the beta.1 shadowing warning.

### Upgrade and limits

Install in a new Experts subfolder with both root source files and the full Include tree. Re-enter inputs manually. The old single-row CSV schema and session-only peak cannot be imported. Use [installation](INSTALLATION.md), [manual](docs/USER_MANUAL.md) and [actual test results](docs/RESULTS.md). Reports are private. Wait for broker checks before considering a stable release.

## 2.0.0-beta.1 · supplied archive

Added a two-theme English/Hindi panel, explicit TP and net reward, daily net, session drawdown, three warning thresholds, three extra watch symbols and a one-row CSV snapshot. This identifies the supplied source, without asserting it was released on GitHub.

## 1.0 · original repository

Read-only market-entry preview, percentage sizing, cost and margin checks, stale-quote protection and portable math tests.
