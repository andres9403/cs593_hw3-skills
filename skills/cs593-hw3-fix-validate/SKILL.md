---
name: cs593-hw3-fix-validate
description: HW3 Part 3 - implement a minimal, general fix for issue 2069 in Jinja 3.1.6 from the accepted root cause, then validate it with the red reproduction tests, a runtime-oracle test matrix, non-vacuity checks, and the full regression suite. Iterates on failures instead of claiming success.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-issue-to-pr, mutation-testing) for HW3
---

# HW3 Part 3: Fix and Validate

Read [HW3 conventions](../cs593-hw3-conventions/SKILL.md). Require an accepted `## Root cause` in `hw3/agent-log.md`; if absent, route to `cs593-hw3-root-cause`. The patch must fix the mechanism, not the reporter's template, and must not simply stop reporting names inside conditionals.

## 1. Design before editing

In the log, write a short plan: the change, why it addresses the root cause, what other callers of the touched code exist (`grep` them), and what could regress (#1253 behavior, partial-branch reporting, loops/macros/blocks scoping, rendering). If two designs are plausible, name both, choose one, and say why. Keep the diff small and in the existing style of the touched module.

## 2. Implement

Edit only the necessary file(s) under `src/jinja2/`. Add a `CHANGES.rst` entry under a new unreleased `3.1.7` section mirroring existing entries (`-   <sentence> :issue:`2069``). No unrelated reformatting, renames, or new dependencies.

## 3. Validation gate (all must pass before claiming success)

**a. Reproduction tests.** Re-run the Part 1 tests unchanged: `30-fix-repro-green.txt`. If a test needed changing, justify it in the log - changing a test to fit the fix is a red flag.

**b. Expected-behavior matrix.** Add tests to the same test file. Decide each expectation from runtime semantics *before* running it, and write the reason as a short comment. Cover at least:

| Shape | Expected |
|---|---|
| assigned in every branch of `if/else` and `if/elif/else` | not undeclared |
| assigned in only some branches, or `if/elif` with no `else` | undeclared |
| nested `if`s: all paths assign / one inner path misses | not undeclared / undeclared |
| read inside a branch before its own assignment | undeclared |
| block `set` (`{% set x %}...{% endset %}`) in all branches | not undeclared |
| tuple unpacking `{% set a, b = ... %}` in all branches | not undeclared for both |
| branch-local names inside `for`, `macro`, `call`, `with`, `block` bodies | consistent with scoping on 3.1.6 |
| the #1253 scenario | unchanged from 3.1.6 |
| names used in conditions themselves (`control`) | still undeclared |

**c. Runtime oracle (guards against wrong expectations).** For each matrix template, check the claim empirically: render with every combination of condition values, once with the candidate name absent from the context and once with a unique sentinel value for it (use `StrictUndefined` to expose missing lookups). A name truly needs the context iff some path's output contains the sentinel or raises `UndefinedError` without it. Put this as a parametrized test helper or a diag script, and log any case where the oracle disagrees with your written expectation - then fix the expectation or the patch, whichever is wrong, and say which.

**d. Non-vacuity.** In a disposable copy (never `git checkout --` the candidate), revert just the fix and confirm the reproduction and new all-branch tests go red, while partial-branch tests stay green (they should pass on both). Save as `31-fix-nonvacuity.txt`.

**e. Regression suite.** Run the full suite (`python -m pytest -v --tb=short`), compare against `01-setup-baseline-suite.txt`, and save `32-fix-full-suite.txt`. Any new failure is a regression until proven otherwise. Also run `pre-commit run --files <changed files>` (or `flake8`/`black --check`) and `mypy` if available; report anything skipped.

**f. Rendering parity.** If the patched code is shared with the compiler, render a set of templates (the matrix plus a few from `tests/`) on base vs. patched and confirm identical output/exceptions.

If any gate fails: log the failure verbatim as a failed attempt (`Attempt N`), analyze, adjust, and rerun the whole gate. Do not narrow tests to get green. After three failed attempts, stop and ask the student for direction.

## 4. Self-review

Before the checkpoint, read the final diff (`git diff 3.1.6 -- src/ CHANGES.rst`) as a skeptical reviewer: does it handle the general class, any `else`-less edge case, or names assigned via other statements? List remaining limitations honestly (e.g. constructs not covered, semantics debatable).

## 5. Commit and checkpoint

Commit separately: `Fix find_undeclared_variables for names set in all if branches (#2069)` (source + changelog), then `Add validation tests for #2069` (tests + evidence). Do not push. Checkpoint per conventions with a before/after table (test -> base result -> patched result). Screenshots to suggest: red-then-green run, the diff, any failed attempt and its correction, the full-suite summary line. Recommend `cs593-hw3-submit-report`.
