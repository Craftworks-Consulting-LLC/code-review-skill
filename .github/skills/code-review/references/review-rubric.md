# Review Rubric

**Version:** 2.0.0

This doc defines the checklist, scoring model, guardrails, and invocation patterns for the
code-review skill. It closes determinism gaps from an earlier draft: undefined severity, unscoped
"soft" checklist items (SOLID/KISS/modularity), an undefined "core categories" set, a vague
scope-default rule, and unspecified evidence format. See [SKILL.md](../SKILL.md) for the overall
skill contract.

## Changelog

- `2.0.0` — Added Applicability/Signal/Verdict structure to every checklist item; split `S5` OWASP
  catch-all into concrete OWASP-mapped rows (`S5`-`S9`); added severity rubric (§4); defined "core
  categories" (§6); added strict scope-resolution order (§7); added evidence format requirement
  (§9); added threshold override mechanism (§6).
- `1.0.0` — Initial rubric: checklist IDs `G1`-`G10`, `S1`-`S5`, `D1`-`D6`, `T1`-`T5`, `C1`-`C6`;
  outcome values; configurable scoring thresholds; guardrails; rationalization table.

## 1. Purpose

Give the code-review skill a stable, referenceable checklist where every item states **when it
applies**, **what counts as evidence**, and **how to decide Pass vs. Fail** — so that design
concepts like SOLID, KISS, and OWASP categories are applied only when the change plausibly triggers
them, instead of being enforced uniformly or left to unscoped judgment. Findings cite IDs (e.g.
`S2`) instead of re-describing the check inline.

## 2. How to Read Each Checklist Item

Every item has three parts:

- **Applicability** — concrete conditions under which the item is in scope. If not met, the item is
  auto-marked `N/A` with the trigger condition as the stated reason — no judgment call needed.
- **Signal** — what evidence to look for, ordered from most to least objective. Prefer the highest
  tier available:
  1. *Tool-verifiable*: lint, typecheck, test, static analysis, dependency/SCA scan output.
  2. *Pattern-matchable*: a concrete, nameable code shape (e.g. string-concatenated SQL, a class with
     5+ unrelated public responsibilities).
  3. *Judgment-based* (last resort): reviewer states one sentence of reasoning tied to the specific
     diff, not a general opinion about the concept.
- **Verdict rule** — the concrete condition for `Fail` vs. `Pass`, phrased so it only penalizes
  problems the diff itself could reasonably address without scope creep.

### ID stability rule

Once published, an ID's meaning is frozen. Renumbering, removing, or repurposing an ID is a
breaking change requiring a version bump. New items append at the end of their area's range.

## 3. Checklist by Area

### General (`G1`–`G10`)

| ID | Check | Applicability | Signal | Verdict |
| --- | --- | --- | --- | --- |
| `G1` | Code performs its intended function | Always | Diff logic vs. stated intent/linked issue; test results | Fail if logic contradicts stated intent or tests demonstrate wrong behavior |
| `G2` | Code is easily understood | Always | Naming, control-flow depth, function length in the diff | Fail only on concrete obstruction (e.g. unexplained magic numbers, 5+ levels of nesting introduced by this diff) |
| `G3` | Conforms to agreed conventions | Repo has a documented style/lint config | Linter/formatter output | Fail on any linter violation in changed lines; `N/A` if no convention/lint config exists |
| `G4` | No redundant/duplicate code | Diff adds >1 similar block | Side-by-side comparison of new blocks | Fail if new code duplicates logic already present elsewhere in the diff or immediately adjacent existing code |
| `G5` | Code is as modular as practical for this change | Diff adds/modifies a function or class | Responsibility count of touched units | Fail if a touched function/class takes on a clearly separable new responsibility **and** splitting it stays within this diff's scope; otherwise `N/A` or note as follow-up, not a blocking Fail |
| `G6` | Global variables replaceable | Diff introduces a new global/module-level mutable state | Declaration site | Fail if a new global could be passed as a parameter or scoped locally without broader refactor |
| `G7` | No commented-out code | Always | Line-level diff scan for disabled code | Fail if any commented-out code block is added |
| `G8` | Loops have bounded, correct termination | Diff adds/modifies a loop | Loop condition and increment/exit logic | Fail if a new loop lacks a clear bound or has an off-by-one/incorrect exit condition |
| `G9` | Reuse of library functions over custom code | Diff hand-rolls logic with a common equivalent (e.g. date parsing, deep clone) | Diff content vs. known standard-library/already-a-dependency equivalents | Fail only if an equivalent is already a project dependency; do not Fail for hypothetical new dependencies |
| `G10` | No leftover logging/debug code | Always | `console.log`/`print`/debugger statements etc. added in diff | Fail if present and not behind an existing logging framework/level |

### Security (`S1`–`S9`)

Concrete, OWASP-mapped rows replace an earlier catch-all. Each row only applies when the diff
touches the relevant surface — this is what keeps OWASP coverage contextual rather than a blanket
enforcement.

| ID | Check | Applicability | Signal | Verdict |
| --- | --- | --- | --- | --- |
| `S1` | Inputs validated/encoded (type, length, format, range) | Diff accepts external input (user, file, network, env) | Validation/sanitization call sites around new input handling | Fail if new input reaches logic/storage/output without validation present anywhere in the call path shown in the diff |
| `S2` | Third-party/library errors are caught | Diff calls a third-party API/SDK that can throw or return an error | Try/catch or error-return handling around the call | Fail if a new call site has no error handling and failure would propagate unhandled |
| `S3` | Output values checked/encoded | Diff renders or serializes data from a non-constant source | Encoding/escaping at the output boundary | Fail if dynamic data reaches an output boundary (HTML, SQL, shell, markdown, log) without the standard encoding mechanism already used elsewhere in the codebase |
| `S4` | Invalid parameter values handled | Diff adds/modifies a function with externally-reachable parameters | Guard clauses / schema validation | Fail if an invalid value (null, out-of-range, wrong type) would reach unsafe logic instead of being rejected |
| `S5` | OWASP A01/A03 — Injection (SQL/shell/template) | Diff builds a query, shell command, or template string from variable input | String concatenation/interpolation vs. parameterized APIs | Fail if user-influenced data is concatenated into a query/command/template instead of using parameterization |
| `S6` | OWASP A02 — Cryptographic failures | Diff adds/modifies storage or transmission of credentials, tokens, or sensitive data | Encryption/hashing calls, algorithm choice | Fail if sensitive data is stored/transmitted in plaintext or with a known-broken algorithm (e.g. MD5/SHA1 for passwords) |
| `S7` | OWASP A05 — Security misconfiguration | Diff touches config files, CORS, headers, default credentials, or framework security settings | Config diff | Fail if a change weakens a default (e.g. disables TLS verification, opens CORS to `*` for authenticated endpoints) |
| `S8` | OWASP A07 — Identification/auth failures | Diff touches auth/session/token logic | Session handling, token expiry/validation logic | Fail if auth checks can be bypassed, sessions aren't invalidated, or tokens aren't validated server-side |
| `S9` | OWASP A08/A09 — Data integrity / logging & monitoring gaps | Diff touches deserialization, auto-update logic, or security-relevant event logging | Deserialization source trust; presence of audit logging for sensitive actions | Fail if untrusted data is deserialized without integrity checks, or a new sensitive action (auth, permission change) isn't logged |

Rows `S5`-`S9` are deliberately a curated subset of OWASP Top 10 categories most likely to appear in
ordinary application-code diffs (not infra/network-layer categories like A04/A06/A10, which usually
require dedicated infra review). If this skill is later used for infra-heavy repos, append new IDs
(`S10`+) rather than renumbering.

### Documentation (`D1`–`D6`)

| ID | Check | Applicability | Signal | Verdict |
| --- | --- | --- | --- | --- |
| `D1` | Comments describe intent | Diff contains non-obvious logic (branching on business rules, workarounds) | Presence of a comment near the non-obvious logic | Fail if a non-obvious decision has zero explanation anywhere (comment, commit message, or PR description) |
| `D2` | Functions commented | Repo convention requires doc-comments (e.g. public API, exported functions) | Doc-comment presence on new/changed public functions | `N/A` if repo has no doc-comment convention; otherwise Fail if missing on new public functions |
| `D3` | Edge cases described | Diff explicitly handles an edge case (null, empty, boundary) | Comment or test name referencing the edge case | Fail if an edge-case branch exists with no explanation in code, test, or PR description |
| `D4` | Third-party usage documented | Diff adds a new third-party dependency/API usage | README/comment referencing why/how it's used | `N/A` for internal-only diffs; Fail if a new external dependency is added with zero context anywhere |
| `D5` | Data structures/units explained | Diff introduces a new data structure or unit-bearing value (ms vs. s, bytes vs. KB) | Naming or comment clarifying units | Fail if an ambiguous unit/structure is introduced with no clarifying name or comment |
| `D6` | Incomplete code flagged | Diff contains a stub, placeholder, or partial implementation | `TODO`/`FIXME` marker or explicit note | Fail if incomplete code exists with no marker at all |

### Testing (`T1`–`T5`)

| ID | Check | Applicability | Signal | Verdict |
| --- | --- | --- | --- | --- |
| `T1` | Code is testable | Diff adds new logic that is unit-testable in principle | Constructor/dependency injection, pure-function boundaries | Fail if new logic hard-codes a dependency (e.g. direct network/file call with no seam) that blocks unit testing |
| `T2` | Tests exist and are comprehensive | Diff adds/changes behavior | Presence of new/updated tests; coverage delta if tooling available | Fail if behavior-changing code has no corresponding test; `N/A` for pure refactors with unchanged behavior and existing coverage |
| `T3` | Tests validate intended behavior, not just execution | Tests exist for the diff | Assertions check meaningful output, not just "no exception thrown" | Fail if a test runs the code but asserts nothing meaningful about its result |
| `T4` | Bounds/out-of-range checked | Diff adds array/index/collection access on variable-length input | Boundary test cases (empty, single item, max) | Fail if new indexed access has no corresponding boundary test and no guard clause |
| `T5` | Test code could use an existing API/helper instead | Diff adds test-only utility/mocking code | Comparison to existing test helpers in the repo | Fail only if an equivalent helper already exists in the repo's test suite |

### Design Concepts (`C1`–`C6`)

These are the most context-dependent items — the Applicability column is what prevents blanket
enforcement of SOLID/KISS on diffs that don't actually warrant it.

| ID | Check | Applicability | Signal | Verdict |
| --- | --- | --- | --- | --- |
| `C1` | SOLID principles | Diff adds/modifies a class, interface, or module boundary | Responsibility count, dependency direction, interface usage | Fail only if a specific SOLID violation is both clearly present **and** fixable within this diff's scope (e.g. SRP violation in a class this diff already rewrites); do not Fail for pre-existing structure the diff doesn't touch |
| `C2` | Appropriate use of design patterns | Diff introduces a recognizable pattern (factory, strategy, observer, etc.) or reinvents one | Pattern usage vs. simpler alternative | Fail if a pattern is applied where a simpler construct would suffice, or a well-known pattern is partially/incorrectly reimplemented |
| `C3` | Four rules of simple design | Diff adds new production code | Tests pass, reveals intent, no duplication, minimal elements — in that priority order | Fail only on the specific rule violated, citing which of the four |
| `C4` | DRY | Diff introduces logic that duplicates existing logic elsewhere in the touched files | Side-by-side duplication | Fail if duplication exists within files already open in this diff; do not Fail for duplication only discoverable via full-repo search unless already evident |
| `C5` | KISS | Diff introduces complexity (abstraction layer, generic framework, config system) for a narrow current need | Number of indirection layers vs. actual current call sites | Fail if added complexity has no current use beyond one call site and no stated near-term need |
| `C6` | Composition over inheritance | Diff introduces a new inheritance relationship | Class hierarchy shape, `is-a` vs. `has-a` fit | Fail if new inheritance models a `has-a`/behavior-sharing relationship rather than a true `is-a` relationship |

## 4. Severity Rubric

Every `Fail` must be assigned a severity using these concrete criteria (apply the highest-matching
tier):

| Severity | Criteria (any one qualifies) |
| --- | --- |
| `high` | Any `S1`-`S9` Fail with a plausible exploit path reachable from untrusted input; data loss/corruption; auth/authorization bypass; crash or unhandled exception on a common path (`G1`, `G8`, `T4`) |
| `medium` | Behavior-incorrect but not exploitable/crashing (`G1` logic bug on an edge path); missing tests for new behavior (`T2`); `G4`/`G9` duplication that will cause maintenance drift; `C1`-`C6` violation that is fixable in-scope but not yet causing a defect |
| `low` | Style/convention (`G3`), documentation gaps (`D1`-`D6`), leftover debug code (`G10`), naming/readability (`G2`) |

Severity is derived from the checklist ID's category by default (Security → starts at `high`;
Docs/style → starts at `low`) and then adjusted down/up only with a stated reason (e.g. "`S1` input
validation gap, downgraded to medium: input is only reachable from an authenticated admin-only
route").

## 5. Per-Item Outcome Values

`Pass`, `Fail`, `Unverified`, `N/A`. `Unverified`/`N/A` never count as `Pass`, and every non-`Pass`
must state why (the Applicability trigger supplies this automatically for `N/A`).

## 6. Scoring and Core Categories

**Core categories** (always included in the overall-outcome calculation when any item in them is
applicable): **General** and **Security**. These map directly to correctness and safety, which apply
to virtually every diff.

**Conditional categories** (included only when ≥1 item is applicable to the diff): **Documentation**,
**Testing**, **Design Concepts**. If zero items in a conditional category are applicable (e.g. a
one-line constant-value change touches no class/module boundary, so all of `C1`-`C6` are `N/A`), the
category is omitted from the overall-outcome roll-up entirely and noted as "not evaluated: no
applicable items."

Per-area score:

$$\text{score} = \frac{\text{items Passed}}{\text{applicable items (excludes N/A)}}$$

Overall outcome uses the average of all **included** categories' scores (core + any conditional
category with applicable items):

Evaluate in this exact order and stop at the first matching rule — later rules are only reached if
all earlier ones fail to match:

1. `Fail` — average `< 60%`, or more than one unresolved `high`-severity `Fail`
2. `Needs Review` — average `< 80%`, or any single unresolved `high`-severity `Fail`
3. `LGTM` — average `== 100%` (every applicable item across included categories is `Pass`) — no
   `Fail` and no `Unverified`
4. `Approve` — average `>= 80%` (covers all remaining cases, i.e. `80% <= average < 100%` with no
   `high`-severity `Fail`)

All comparisons use the exact (possibly fractional) average, not a rounded value — e.g. `79.9%`
does not round up to `80%`.

**Configurable thresholds:** the 80/60% cutoffs are defaults. Override by placing a
`.code-review.json` (or equivalent config recognized by the skill) at the repo root with an
`outcomeThresholds: { approve: number, needsReview: number }` key. If absent, defaults apply. The
report must state which thresholds (default or overridden) were used.

## 7. Scope Resolution (Deterministic Default)

When invoked with no explicit scope (`/code-review`), resolve scope using this strict, ordered
fallback — stop at the first condition that matches:

1. Staged changes exist → review staged changes.
2. No staged changes, but uncommitted working-tree changes exist → review uncommitted changes.
3. No uncommitted changes, current branch differs from its base → review current branch vs. that
   base. Resolve "base" as: the associated PR's target/base branch if one exists for the current
   branch; otherwise the repository's default branch (e.g. `main`/`master` as configured on the
   remote, not the branch's tracked upstream, since a pushed feature branch's upstream is typically
   itself — e.g. `origin/<feature>` — which would show zero diff). Compute the diff from the merge
   base (`git merge-base`) of the current branch and that base branch, not a direct two-branch diff,
   so only commits unique to the current branch are reviewed.
4. None of the above → report that there is nothing to review; do not fall back to a full-repo audit.

## 8. Use Cases / Invocation Patterns

```text
/code-review my branch against main
/code-review PR 123
/code-review my branch
/code-review this file
/code-review file.ts, enum.ts
/code-review my staged changes
/code-review my uncommitted changes
/code-review
```

## 9. Evidence Format

Every `Fail` (and every `Unverified`) must cite evidence in this shape:

```text
<file path>#L<start>-L<end>: <one-sentence description of what's there>
```

For tool-verifiable signals (lint/test/build output), cite the exact tool output line instead of/in
addition to a file reference. Evidence without a file+line locator (for diff-local findings) or a
tool-output line (for tool-verifiable findings) is insufficient and the item should be marked
`Unverified` rather than `Fail`.

## 10. Guardrails

- Review only the requested scope; flag unrelated items separately rather than folding them in.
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

Additionally, per [security.md](security.md): never commit or reproduce secrets/API
keys/credentials discovered during a review, including in report output or examples — redact the
value and cite only the file/line location, and flag hardcoded secrets as a `high`-severity finding
(`S1`/`S6`).

## 11. Rationalizations to Resist

| Rationalization | Why it's wrong |
| --- | --- |
| "The change is small, skip the review." | Change size doesn't correlate with risk. Small changes can still introduce serious issues. |
| "There are findings, I'll just fix them." | This is a review-only skill. Findings are reported with recommended fixes, never applied. |

## 12. Report Structure Reminders

1. 2–3 sentence summary of the changes.
2. Notable/unique areas worth specific attention.
3. Findings table: `id`, `severity`, `issue`, `evidence` (per §9 format), `recommended fix` — sorted
   by severity, capped at ~10.
4. Per-area scores (§6), noting any category omitted as "not evaluated."
5. Overall outcome (§6) and which thresholds (default/overridden) were used.
6. Context used (files, commands run, PR/branch info, scope-resolution step taken per §7).
7. Self-review the output for correctness before concluding.

## 13. Orchestration Note (Open Design Question)

This rubric is written to support either:

- **A single skill with internal per-area passes** (General/Security/Docs/Testing/Concepts), each
  filtering its checklist subset by Applicability before scoring, then merging into one report; or
- **An orchestrator plus specialized sub-skills** (e.g. a standalone security-only skill reusing
  `S1`-`S9`), if independent invocation (`/security-review` alone) is wanted later.

Either shape reuses the same Applicability/Signal/Verdict rows and severity rubric — the choice only
affects invocation surface, not the rubric content. Default: single-skill-with-internal-passes (see
[SKILL.md](../SKILL.md) Procedure), unless standalone invocation is explicitly needed later.
