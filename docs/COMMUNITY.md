# Community plan · 90 days

All text below is draft material for Mudit-2006 to review. No post, invitation, account, issue or discussion has been created. Share only with explicit owner approval, where community rules allow it, and only once the linked beta is publicly available. Link to a tested revision with its limitations.

## Schedule

| Days | Audience and activity | What to learn |
| --- | --- | --- |
| 1–15 | Prepare a five-minute demo checklist and sample gold calculation. Invite willing users through approved channels. | Can a new user compile, set a stop and understand why a size was withheld? |
| 16–30 | Seek feedback on different broker suffixes, tick sizes and account currencies. Ask bilingual volunteers to review one screen. | Which assumptions break? Which labels mislead or clip? |
| 31–45 | Summarize confirmed reports and the fixes awaiting retest. Invite a small regression test or documentation correction. | Can another person reproduce the problem without financial data? |
| 46–60 | If enabled, host a Q&A in Discussions and maintain a short index of resolved questions. Review available netting and hedging coverage. | Which entries should become FAQ items or new test fixtures? |
| 61–75 | Ask original reporters, with consent, to verify fixes against the exact candidate. Publish only approved, sanitized notes. | Did the fix resolve the issue across the reported setups? |
| 76–90 | Review real participation, unresolved blockers, maintenance capacity and release evidence. Plan follow-up based on gaps. | Which capabilities have independent verification and which require another beta? |

Keep an opt-in record of reproducible reports, verified setups, response times, regressions caught, reviewed PRs and confirmed fixes. Use public links or permissioned summaries. Do not infer unique users from downloads. Avoid bulk messaging, paid reactions, fabricated activity and requests for stars.

## Beta invitations

**Short invitation**

> Would you try one position-size calculation on an MT5 demo chart? I maintain MT5 Risk Manager and would like a second check on a symbol with a broker suffix. Pick a fictional budget and compare the lot estimate with your calculation. Please share the terminal build, tick size, lot step and any discrepancy. No trades or account screenshots are needed.

**Translation invitation**

> I’m looking for a Hindi or Gujarati reader to check whether the words for drawdown, booked profit and position size make sense on a small chart. One correction with a suggested replacement would help. The sample screenshots use fictional numbers. Please use those instead of sharing your own account screen.

## Platform drafts

### MQL5 community introduction

> I maintain MT5 Risk Manager, an MIT-licensed, read-only Expert Advisor. The panel estimates lot size from a stop using OrderCalcProfit, checks margin and shows account-level statistics. I’d especially appreciate a technical review of volume steps, overnight broker sessions and how separate fee entries are reported. The source includes a portable test harness and an offline MT5 script. Connected demo coverage is still in progress. If you try it, please use sample values and remove identifying details.

### Reddit introduction

**Proposed title** — Feedback wanted on an open-source MT5 position-size calculator for gold and FX

> I wrote this tool and maintain the repository. A stop five price units away on gold can mean very different money amounts across contracts. I’m testing whether an MT5 panel makes the assumptions clear enough to catch mistakes. It reads broker estimates and never sends orders. If your community allows a beta link, I’d value a demo-only comparison on a suffix symbol or an unusual volume step. Please include your expected math and skip account details. There are no returns claims or requests for follows.

### LinkedIn announcement

> I’m preparing a source beta of MT5 Risk Manager for demo feedback. One question shaped this build. Can someone see exactly how a stop, commission estimate and volume step affect the amount at risk? The project includes a three-language chart panel and tests that separate offline checks from broker verification. I’d welcome one reproducible calculation example or a review of the Hindi and Gujarati labels. Please keep account information private.

After approval, add the verified beta link and [test guide](../TESTING.md). Avoid publishing a link to a stable revision that lacks the advertised features.

## Suggested GitHub Discussions categories

- **Q&A** — installation, quote age and reading the statistics.
- **Demo comparisons** — fictional broker examples with independent calculations.
- **Translations and accessibility** — label clarity, scaling and keyboard usability.
- **Design proposals** — alternative accounting conventions with worked examples.
- **Maintainer announcements** — tested versions, open limitations and regression summaries.

## Feedback card

- Version, terminal build, theme, language and Windows scale
- Synthetic symbol example, currency, tick and lot rules
- Actions and fictional inputs
- Expected result and how you calculated it
- Observed result, whether it repeats and how it affects use
- Optional retest result and permission to acknowledge your contribution

Use [demo reports](../.github/ISSUE_TEMPLATE/demo.md) for non-sensitive results and the [private reporting policy](../SECURITY.md) for security concerns. Never request account numbers, raw exports, credentials, live trades or private strategies.
