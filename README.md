# Code Review Skill

A reusable skill for reviewing code changes and returning structured findings.

## Table of Contents

- [Status](#status)
- [Code Review Skill (Project Overview)](#code-review-skill-project-overview)
- [Repository Structure](#repository-structure)
- [Quick Start](#quick-start)
- [Installation (GitHub-First)](#installation-github-first)
- [License](#license)

## Status

Shipped as an installable skill (`.github/skills/code-review/`) with a full rubric and
checklist-ID-referenced findings. Ongoing work (examples, CI coverage) is still in progress.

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

1. Read [.github/skills/code-review/SKILL.md](.github/skills/code-review/SKILL.md).
2. Run through `examples/sample-input.md` and compare with `examples/sample-output.md`.
3. Propose refinements via issues or pull requests.

## Installation (GitHub-First)

The deployable unit is the `.github/skills/code-review/` folder (`SKILL.md` plus
`references/`). Everything else in this repo (`docs/`, `notes/`, `examples/`) is this project's
own development and reference material and is not meant to be copied into a consuming repo.

Always pin to a released tag (e.g. `v1.0.0`), not `main` — the rubric has its own versioned
changelog and a future release could change checklist IDs or scoring behavior.

### Option A — git submodule

```sh
git submodule add https://github.com/Craftworks-Consulting-LLC/code-review-skill.git vendor/code-review-skill
git -C vendor/code-review-skill fetch --tags
git -C vendor/code-review-skill checkout v1.0.0
git add vendor/code-review-skill
mkdir -p .github/skills
cp -r vendor/code-review-skill/.github/skills/code-review .github/skills/code-review
```

### Option B — direct copy

```sh
git clone --branch v1.0.0 --depth 1 https://github.com/Craftworks-Consulting-LLC/code-review-skill.git /tmp/code-review-skill
mkdir -p .github/skills
cp -r /tmp/code-review-skill/.github/skills/code-review .github/skills/code-review
```

After copying, agent tooling (VS Code, Claude, etc.) that discovers skills under
`.github/skills/` will load `code-review/SKILL.md` automatically.

Registry publication (e.g. an emerging Claude/agents skills directory) is a possible future,
optional step — not required for this install path.

## License

MIT
