# Maintainer workflow

The project lives at [Mudit-2006/MT5-Risk-Manager](https://github.com/Mudit-2006/MT5-Risk-Manager). Mudit-2006 is the project owner. Keep main usable. Work on a branch, review a focused diff and link genuine issue reports where they exist. A local candidate, a published pre-release and a stable release are separate milestones.

## Triage

1. Check for exposed credentials, statements, reports or private strategies before discussing details. Follow [SECURITY.md](SECURITY.md) for sensitive material.
2. Reproduce using fictional data and the exact revision. Record whether a discrepancy is a calculation error, a broker convention, unclear wording or a terminal problem.
3. Assign a priority using the table. Suggested status labels are needs-details, reproduced, in-review, needs-demo and verified. These are suggestions for the repository owner.
4. Link the smallest failing test and fix. Ask for a retest only with consent. Close with expected behavior, tested revision and known gaps. Reopen a regression with evidence.

| Priority | Example | Handling |
| --- | --- | --- |
| P0 | Execution path, private data leak, materially excessive size | Pause distribution, notify the owner privately and investigate before any release. |
| P1 | Stale size, broken compilation, incorrect loss or transfer handling | Block stable release. Add a regression and obtain a second review if available. |
| P2 | Unclear metric, session discrepancy, inaccessible control | Reproduce, prioritize by consequence and schedule a focused fix. |
| P3 | Copy edit, example or optional enhancement | Review in a regular maintenance batch. Mark beginner-friendly only when the scope is clear. |

## Review and release

- Review arithmetic independently. Check currency, quote side, tick grid, fees, ambiguous history, fail-closed behavior and what happens when data goes missing. For UI changes inspect three languages, both palettes, scaling and object ownership.
- Run `python tests/check.py` and the relevant [native tests](TESTING.md). Record skipped cases. Keep permission scopes minimal in Actions. Never run untrusted contributions with private account files, secrets or elevated terminal access.
- Keep `VERSION` authoritative for the semantic version. Update the EA description, settings constant, README, results and changelog. MetaEditor's numeric property remains `2.00` for the 2.0 line. Use beta.N or rc.N until the release gates are met.
- Follow the [release checklist](docs/RELEASE_CHECKLIST.md). Obtain explicit owner approval before pushing this candidate, merging, publishing a release or posting outreach. Retain the previous verified tag and document rollback.

[Community drafts](docs/COMMUNITY.md) · [Roadmap](ROADMAP.md) · [Open-source program assessment](docs/OSS_READINESS.md)
