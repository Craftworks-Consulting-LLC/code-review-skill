# Sample Output

## Review Scope

- Target: GitHub PR #123
- Files reviewed: src/review_engine.py, src/report_formatter.py
- Scope resolution: explicit PR number provided (rubric §7 fallback not needed)
- Focus: correctness, security, test coverage impact

## Summary

This PR adds markdown table rendering for review findings and a new formatter error path. The
change is small but touches an output boundary and an error-handling path in a third-party call,
both of which are in scope per the rubric's Security checklist.

## Notable Areas

- `report_formatter.py` renders user-controlled text directly into markdown table cells with no
  escaping of `|` or newline characters.
- `review_engine.py` calls a third-party diff-parsing library without handling its documented
  exception type.

## Findings

| id | severity | issue | evidence | recommended fix |
| --- | --- | --- | --- | --- |
| `S3` | high | Output values rendered without encoding | src/report_formatter.py#L42-L47: finding text is interpolated into a markdown table cell with no escaping of `\|` or newlines | Escape `\|` and newline characters before interpolating into table cells |
| `S2` | medium | Third-party call has no error handling | src/review_engine.py#L88-L95: `diff_parser.parse()` call has no try/except around a call documented to raise `ParseError` | Wrap the call in a try/except and surface a reviewable error instead of propagating |
| `T2` | medium | New behavior has no corresponding test | src/report_formatter.py#L42-L47: new table-rendering branch has no test exercising special characters | Add a test asserting `\|`/newline input is escaped in rendered output |
| `G2` | low | Unexplained magic number | src/report_formatter.py#L51: `10` used directly as a findings cap with no named constant or comment | Extract to a named constant (e.g. `MAX_FINDINGS_DISPLAYED`) |

## Per-Area Scores

- General: 3/4 applicable items Passed (75%) — `G2` Fail
- Security: 2/4 applicable items Passed (50%) — `S2`, `S3` Fail; `S5`-`S9` not applicable (no
  injection, crypto, config, auth, or deserialization surfaces touched)
- Testing: 1/2 applicable items Passed (50%) — `T2` Fail
- Documentation: not evaluated — no applicable items (no non-obvious logic, new public functions, or
  new dependencies introduced)
- Design Concepts: not evaluated — no applicable items (no new class/module boundary introduced)

## Overall Outcome

**Fail** — average across included categories (General, Security, Testing) is 58.33%, which is
below 60% (rubric §6 rule 1: `Fail` — average `< 60%`, or more than one unresolved `high`-severity
`Fail`). This rule is evaluated first and matches regardless of the single `high`-severity Fail
(`S3`); it is not overridden by `Needs Review`. Thresholds used: defaults (Fail `< 60%`, Needs
Review `< 80%`, LGTM `== 100%`, Approve `>= 80%`).

## Verification Summary

- Tests: not run (not provided in context)
- Lint: not run (not provided in context)

## Context Used

- Files: src/review_engine.py, src/report_formatter.py
- No commands executed (read-only diff review)
- Scope: GitHub PR #123, explicit target

## Follow-Ups

1. Add unit test for empty findings behavior.
2. Add output sanitization tests for markdown rendering.

---

## Sample Output (Single File, Clean Result)

### Review Scope

- Target: uncommitted changes
- Files reviewed: src/report_formatter.py
- Scope resolution: no staged changes; uncommitted working-tree changes found (rubric §7, step 2)
- Focus: default (all applicable categories)

### Summary

This change adds a `max_findings` parameter to the formatter with a sensible default, no behavior
change for existing callers, and an accompanying test.

### Notable Areas

- No non-obvious logic, new dependencies, or new class boundaries were introduced, so Documentation
  and Design Concepts have no applicable items.

### Findings

No findings. All applicable checklist items Passed.

### Per-Area Scores

- General: 4/4 applicable items Passed (100%)
- Security: 4/4 applicable items Passed (100%)
- Testing: 2/2 applicable items Passed (100%)
- Documentation: not evaluated — no applicable items
- Design Concepts: not evaluated — no applicable items

### Overall Outcome

**LGTM** — average across included categories (General, Security, Testing) is 100%; every
applicable item Passed (rubric §6 rule 3).

### Verification Summary

- Tests: `pytest src/test_report_formatter.py` — passed (3 passed)
- Lint: `ruff check src/report_formatter.py` — no issues

### Context Used

- Files: src/report_formatter.py
- Commands run: pytest, ruff (read-only, no auto-fix flags)
- Scope: uncommitted changes, resolved per rubric §7
