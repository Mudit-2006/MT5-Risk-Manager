# Contributing

Small, reproducible examples are valuable. Try a demo-only calculation, review a translation or add a regression test. A failed check with clear steps is useful evidence.

## First contributions

- Check a Hindi or Gujarati label against the [fictional screenshots](README.md) and suggest a concise replacement.
- Reproduce installation on a clean demo terminal. Report the version, steps and confusing instruction.
- Add a fictional volume grid, midnight edge case or opposite-side position to `tests/broker.stub`.
- Compare a synthetic CSV row with the [manual](docs/USER_MANUAL.md) and explain any mismatch.

## Changes

1. Review the [conduct](CODE_OF_CONDUCT.md) and [security](SECURITY.md) policies. Use the smallest suitable issue template. Keep account data and private material out of issues.
2. Branch from the intended base. Keep each patch focused. Explain the failure and expected behavior. Describe assumptions about broker rules or accounting.
3. Keep the EA read-only. Preserve validation, local privacy, portable checks and all supported panel languages. Update affected docs.
4. Run `python tests/check.py` and relevant [native checks](TESTING.md). State exactly what ran, including skipped tests. Share only redacted results using fictional values.
5. Review your diff before requesting review. Exclude compiled programs, screenshots of real accounts, settings, archives, logs and statement exports. Submit only work you have the right to contribute under the [MIT license](LICENSE).

The [maintainer guide](GITHUB.md) explains review and prioritization. No issue, endorsement or contribution should be manufactured to fill a target.
