# Sample Output

## Review Scope

- Target: GitHub PR #123
- Files reviewed: src/review_engine.py, src/report_formatter.py
- Focus: correctness, security, test coverage impact

## Findings

| area | severity | issue | evidence | recommended fix |
| --- | --- | --- | --- | --- |
| correctness | medium | Null case not handled in formatter | Missing conditional around empty findings list | Add guard clause and unit test for empty result |
| security | low | User-provided text rendered without normalization | Direct interpolation into markdown table cells | Escape pipe and newline characters in output |

## Verification Summary

- Tests: not run (not provided in context)
- Lint: not run (not provided in context)

## Follow-Ups

1. Add unit test for empty findings behavior.
2. Add output sanitization tests for markdown rendering.
