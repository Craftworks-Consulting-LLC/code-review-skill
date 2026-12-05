# Code Review Skill

A reusable skill for reviewing code changes and returning structured findings.

## Status

Early scaffold. The skill contract and examples are intentionally lightweight and will be refined iteratively.

## Code Review Skill (Project Overview)

The loadable, installable skill lives at
[.github/skills/code-review/SKILL.md](.github/skills/code-review/SKILL.md), which agent tooling
(VS Code, Claude, etc.) discovers and loads automatically.

- **Skill contract and procedure:** [.github/skills/code-review/SKILL.md](.github/skills/code-review/SKILL.md)
- **Full rubric (checklist, severity, scoring, guardrails):**
  [.github/skills/code-review/references/review-rubric.md](.github/skills/code-review/references/review-rubric.md)
- **Security notes:**
  [.github/skills/code-review/references/security.md](.github/skills/code-review/references/security.md)

## Repository Structure

- `.github/skills/code-review/SKILL.md`: The loadable skill — contract, procedure, and discovery
  frontmatter. This is what agent tooling reads.
- `.github/skills/code-review/references/`: Full rubric (checklist, severity, scoring, guardrails)
  and security notes, loaded on-demand by the skill.
- `examples/`: Example input/output pairs.
- `docs/`: Architecture and roadmap.
- `.github/`: CI and collaboration templates.

## Quick Start

1. Read `SKILL.md`.
2. Run through `examples/sample-input.md` and compare with `examples/sample-output.md`.
3. Propose refinements via issues or pull requests.

## License

MIT
