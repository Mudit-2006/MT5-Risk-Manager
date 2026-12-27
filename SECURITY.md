# Security and privacy

Report a sizing error that can materially exceed budget, unexpected trade activity, an external request, malicious dependency, unsafe file access or disclosure of account information as a priority. Mention the affected version, including older builds. The beta is under development. No response time or support period is guaranteed.

## Report privately

Use [GitHub private vulnerability reporting](https://github.com/Mudit-2006/MT5-Risk-Manager/security/advisories/new) if enabled. If unavailable, ask the owner for a private reporting channel in a neutral issue. Omit vulnerability details until a private channel is confirmed. Supply minimal reproduction steps using fabricated data, affected versions, impact and any mitigation.

Never send passwords, login identifiers, statements, raw logs, real exports, unredacted screenshots or proprietary EA code. If credentials were exposed, use the broker's official security process promptly. Removing a public post may leave copies.

## Local data

The EA reads the attached terminal account's current figures, server and numeric account identifier for local state separation. It reads trades, positions, active orders, instrument specifications, sessions and prices. It does not ask for passwords. It sends no order, telemetry, mail, web request or push notification. Optional popups and Experts log messages are local.

The terminal's Files folder can hold an unencrypted `RM2_*.bin` record with peak statistics, booked capital and a history marker, plus manually exported `RiskReport_*.csv` summaries. Filenames alone do not provide privacy. Protect that folder and backups. Do not attach these files to reports. The helper's isolated test folders and local terminal caches also stay private.

## Maintainer response

Acknowledge privately, minimize retained information, reproduce with synthetic data and assess affected versions. Pause unsafe releases. Review the fix, add a regression and coordinate a redacted advisory and replacement version with the owner. Credit reporters only by consent.
