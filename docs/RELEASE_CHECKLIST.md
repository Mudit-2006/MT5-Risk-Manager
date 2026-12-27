# Release checklist

For each candidate, record the exact revision, installer layout, test date, terminal/compiler versions, skipped checks, disposition of open issues and reviewer if one participated.

## Candidate

- [ ] Start from reviewed history on a development branch. Confirm main and the original MIT license are intact.
- [ ] Reconcile `VERSION`, EA description, settings, README, test record and changelog. Increment the suffix for a new published candidate. Do not reuse a published tag.
- [ ] Review for order execution, network or DLL additions and leaks. Exclude accounts, generated binaries, private presets, terminal folders, logs, raw CSVs, state files and personal notes.
- [ ] Run `python tests/check.py`. Review the actual hosted workflow for the exact revision once available.
- [ ] Compile the EA and native checks with zero errors and warnings. Save a sanitized summary. Repeat the offline native runner and CSV check.
- [ ] Complete relevant [demo checks](../TESTING.md). Include unverified paths prominently in beta notes. Keep 2.0.0 stable blocked while connected checks or P0/P1 issues remain.
- [ ] Run `python tests/package.py`. Inspect the source ZIP and SHA-256 file under `dist`. Extract into an empty directory, rerun portable checks and compile the extracted EA. Confirm the install path and all assets.
- [ ] Review the release notes, upgrade path, known limitations, privacy guidance and rollback. Verify real evidence for every public test or compatibility statement.

## Publication requires owner approval

- [ ] Obtain explicit authorization for the exact revision, target branch, tag, publication and any announcement. Do not merge or publish as a side effect of CI.
- [ ] After approval, tag only the tested revision. Mark beta or RC builds as pre-releases. Include the verified bundle, digest and notes. Verify links and the downloaded archive independently.
- [ ] Track genuine feedback and regressions. For a serious issue, pause distribution, warn users through approved channels, recommend the last verified version and prepare a new reviewed tag. Preserve the prior record.
