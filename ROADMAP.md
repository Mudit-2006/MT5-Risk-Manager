# Development roadmap

Time windows are proposals from the start of beta testing. Progress depends on evidence. The first release target is 2.0.0 after connected demo verification.

## First 30 days

| Days | Work | Evidence for moving forward |
| --- | --- | --- |
| 1–3 | Rebuild the candidate from the ZIP, verify package contents and repeat the native script. | Build number, test output, checksum and a clean installation record. |
| 4–7 | Compare XAUUSD, EURUSD, GBPUSD, USDJPY and an index with broker specifications. Vary currency, direction, margin and volume. | Reproducible, redacted examples with independent expected values. Open a blocker for any excess sizing. |
| 8–12 | Reconcile history on available demo accounts. Cover ledger windows, separate fees, deposit treatment and partial exits. | Explain or correct every discrepancy. Record untested event types. |
| 13–16 | Check reconnects, rollover, state isolation and changed histories. Profile a large account and timer delays. | Evidence that stale readings clear and transfers leave the intended percentages. |
| 17–21 | Test chart resizing and display scaling. Seek independent Hindi and Gujarati review with screenshots containing only fictional data. | A display matrix and a list of text or accessibility fixes. |
| 22–26 | Fix confirmed issues in focused branches, add failing regression cases, review scope and update user instructions. | Reproduction, fix and retest linked to each resolved problem. |
| 27–30 | Review all blockers and missed coverage. Rebuild and check the package. | Choose another beta or recommend a release candidate in writing. No automatic publication. |

## Beyond the first month

- Consider incremental history aggregation only after measuring actual scan cost and checking whether broker corrections can invalidate cached totals.
- Explore full-position cost allocation as a distinct statistic with partial-fill, reversal and netting fixtures.
- Evaluate more instrument types when contributors supply reproducible contract specifications.
- Keep the read-only safety boundary and local privacy model. Execution, emergency closing and remote account collection are outside the project scope.

[90-day community plan](docs/COMMUNITY.md) · [Release checklist](docs/RELEASE_CHECKLIST.md) · [Maintainer workflow](GITHUB.md)
