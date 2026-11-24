# Review Rubric

**Version:** 1.0.0

This doc defines the checklist, scoring model, guardrails, and invocation patterns for the
code-review skill, implementing the "Review Contract" phase described in `initial-plan.md`. See
[SKILL.md](../SKILL.md) for the overall skill contract (inputs, output shape, non-goals).

## Changelog

- `1.0.0` — Initial rubric: checklist IDs `G1`-`G10`, `S1`-`S5`, `D1`-`D6`, `T1`-`T5`, `C1`-`C6`;
  outcome values; configurable scoring thresholds; guardrails; rationalization table.

## 1. Purpose

Give the code-review skill a stable, referenceable set of checklist items (each with a permanent
ID), a deterministic way to score review areas, and the guardrails/use cases that keep reviews
scoped, evidence-based, and non-destructive. Findings tables produced by the skill should cite these
IDs (e.g. `S2`) instead of re-describing the check inline.

## 2. Checklist by Area

### ID stability rule

Once published, an ID's meaning is frozen. Renumbering, removing, or repurposing an existing ID
(e.g. redefining what `S2` checks) is a **breaking change** and requires a version bump of this
document (see Changelog above). New checklist items append a new ID at the end of their area's
range (e.g. the next General item is `G11`) rather than inserting and shifting existing IDs.

### General (`G1`–`G10`)

| ID | Check |
| --- | --- |
| `G1` | Does the code work? Does it perform its intended function; is the logic correct? |
| `G2` | Is all the code easily understood? |
| `G3` | Does it conform to agreed coding conventions (braces, naming, line length, indentation, formatting, comments)? |
| `G4` | Is there any redundant or duplicate code? |
| `G5` | Is the code as modular as possible? |
| `G6` | Can any global variables be replaced? |
| `G7` | Is there any commented-out code? |
| `G8` | Do loops have a set length and correct termination conditions? |
| `G9` | Can any of the code be replaced with library functions? |
| `G10` | Can any logging or debugging code be removed? |

### Security (`S1`–`S5`)

| ID | Check |
| --- | --- |
| `S1` | Are all data inputs checked (type, length, format, range) and encoded? |
| `S2` | Where third-party utilities are used, are returned errors being caught? |
| `S3` | Are output values checked and encoded? |
| `S4` | Are invalid parameter values handled? |
| `S5` | Consider OWASP 10 Top lists |

### Documentation (`D1`–`D6`)

| ID | Check |
| --- | --- |
| `D1` | Do comments exist and describe the intent of the code? |
| `D2` | Are all functions commented? |
| `D3` | Is any unusual behavior or edge-case handling described? |
| `D4` | Is the use and function of third-party libraries documented? |
| `D5` | Are data structures and units of measurement explained? |
| `D6` | Is there any incomplete code? If so, is it removed or flagged (e.g. `TODO`)? |

### Testing (`T1`–`T5`)

| ID | Check |
| --- | --- |
| `T1` | Is the code testable (no excessive/hidden dependencies, objects can be initialized, test frameworks can use methods)? |
| `T2` | Do tests exist and are they comprehensive (meet agreed code coverage)? |
| `T3` | Do unit tests actually test that the code performs the intended functionality? |
| `T4` | Are arrays checked for out-of-bounds errors? |
| `T5` | Could any test code be replaced with the use of an existing API? |

### Concepts (`C1`–`C6`)

| ID | Check |
| --- | --- |
| `C1` | SOLID design principles |
| `C2` | Appropriate use of design patterns |
| `C3` | Four rules of simple design |
| `C4` | DRY (Don't Repeat Yourself) |
| `C5` | KISS (Keep It Simple) |
| `C6` | Prefer composition over inheritance |

## 3. Per-Item Outcome Values

Each checklist item is scored as one of:

- `Pass`
- `Fail`
- `Unverified` — could not be confirmed with available evidence/tooling
- `N/A` — not applicable to this change's scope

`Unverified` and `N/A` never count as `Pass`. When either is used, the report must briefly explain
why (e.g. "T2 marked N/A: change is documentation-only, no tests apply").

## 4. Section Scoring

For each area (General, Security, Documentation, Testing, Concepts), compute:

$$\text{score} = \frac{\text{items Passed}}{\text{applicable items (excludes N/A)}}$$

Report this per-area score alongside the findings table, similar to a linter/test summary, so the
health of the change is visible at a glance.

## 5. Overall Outcome Thresholds

- `LGTM` — no issues reported whatsoever
- `Approve` — ≥80% of core categories Pass (default)
- `Needs Review` — 60–79% of core categories Pass (default)
- `Fail` — ≤59% of core categories Pass (default)

**Configurable:** the 80%/60% cutoffs above are defaults, not fixed constants. A repository may
override them (e.g. via a config file or invocation flag); when no override is supplied, the
defaults apply. Document the actual thresholds used in the report if they differ from defaults.

Not every change needs every category in scope — state which categories were evaluated and why
others were excluded.

## 6. Use Cases / Invocation Patterns

```
/code-review my branch against main
/code-review PR 123
/code-review my branch
/code-review this file
/code-review file.ts, enum.ts
/code-review my staged changes
/code-review my uncommitted changes
/code-review
```

A bare `/code-review` should default to the most obvious scope (e.g. current branch vs. its base, or
uncommitted changes if present) rather than failing. The review should never expand into a full
repository audit beyond the requested scope.

## 7. Guardrails

These complement (not replace) the guardrails already in [SKILL.md](../SKILL.md):

- Review only the specified scope; flag unrelated items separately rather than folding them in.
- Prefer evidence-based findings; state uncertainty instead of inventing defects.
- Every `Fail` requires cited evidence.
- Never modify files, force-push, or commit anything — this is review-only.
- Run build/lint/tests/formatters/typechecks to verify, but never use auto-fixing flags (e.g.
  `lint --fix`) or any command that writes changes. Wait for commands to finish and inspect output
  before reporting.
- Do not silently install dependencies, change configuration, deploy, or invoke production services.
  If safe execution isn't available, report it as a blocker instead of skipping the check silently.
- Distinguish failures caused by the change from pre-existing failures; don't present pre-existing
  issues as new defects introduced by the change.

## 8. Rationalizations to Resist

| Rationalization | Why it's wrong |
| --- | --- |
| "The change is small, skip the review." | Change size doesn't correlate with risk. Small changes can still introduce serious issues. |
| "There are findings, I'll just fix them." | This is a review-only skill. Findings are reported with recommended fixes, never applied. |

## 9. Report Structure Reminders

1. Start with a 2–3 sentence summary of the changes.
2. Call out a short list of notable/unique areas worth specific attention (e.g. core methods driving
   the workflow).
3. List findings in order of severity, capped at roughly the top 10.
4. Include the per-area scores (§4) and overall outcome (§5).
5. List the context used (files, commands run, PR/branch info).
6. Self-review the output for correctness before concluding.
