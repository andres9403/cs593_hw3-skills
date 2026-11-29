---
name: cs593-hw3-fix-validate
description: CS593 HW3 Part 3 - implement a minimal, general fix from an accepted root cause, then validate it with the reproduction tests, an expected-behavior matrix checked by an independent oracle, non-vacuity checks, and the full regression suite. Iterates on failures instead of claiming success.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-issue-to-pr, mutation-testing) for CS593 HW3
---

# CS593 HW3 Part 3: Fix and Validate

Read [conventions](../cs593-hw3-conventions/SKILL.md) and `<clone>/hw3/context.md`. Require an accepted `## Root cause` in `hw3/agent-log.md`; if absent, route to `cs593-hw3-root-cause`. The patch must fix the mechanism, not the reporter's example, and must not mask the symptom by broadly suppressing the behavior (e.g. silencing a whole category of reports or errors).

## 1. Design before editing

In the log, write a short plan: the change, why it addresses the root cause, other callers of the touched code (`grep` them), and what could regress (the near-misses from Part 2, any earlier fix in this area, shared features). If two designs are plausible, name both, choose one, and say why. Keep the diff small and in the existing style of the touched module.

## 2. Implement

Edit only the necessary production file(s). Add a changelog entry if the project keeps one, mirroring its existing format and referencing the issue. No unrelated reformatting, renames, or new dependencies.

## 3. Validation gate (all must pass before claiming success)

**a. Reproduction tests.** Re-run the Part 1 tests unchanged (`30-fix-repro-green.txt`). If a test needed changing, justify it in the log - changing a test to fit the fix is a red flag.

**b. Expected-behavior matrix.** Add tests to `test_file`, derived from the root cause's input class. Decide each expectation from the documented contract **before** running it and write the reason as a short comment. Cover:

- **Positive cases**: every shape the root cause predicts was wrong, not only the reporter's.
- **Negative cases / near-misses**: inputs that look similar but must keep reporting/raising/behaving as before (a fix that only suppresses output fails these).
- **Composition**: nesting, combination with neighbouring constructs, ordering variations.
- **Variants of the construct**: every syntactic/option form that reaches the patched code.
- **Previously fixed scenarios** in the same area (earlier issues, the change from Part 2): behavior unchanged.
- **Inputs to the construct itself** (arguments, conditions) still handled as before.

**c. Independent oracle (guards against wrong expectations).** Check each matrix expectation through a path other than the code under test: e.g. execute/render/run the input and observe actual runtime behavior across all relevant input combinations, compare with a documented specification, or with an older release where it is known correct. Implement it as a parametrized test helper or diag script. Log every disagreement with your written expectation and resolve it - fix the expectation or the patch, whichever is wrong, and say which.

**d. Non-vacuity.** In a disposable copy (never `git checkout --` the candidate), revert only the fix and confirm the reproduction and positive tests fail, while near-miss tests still pass. Save `31-fix-nonvacuity.txt`.

**e. Regression suite.** Run the full suite with `test_cmd`, compare against `01-setup-baseline-suite.txt`, save `32-fix-full-suite.txt`. Any new failure is a regression until proven otherwise. Run the project's linters/formatters/type checkers on changed files; report anything skipped.

**f. Shared-behavior parity.** If the patched code feeds other features (Part 2 blast radius), compare their outputs on base vs. patched for representative inputs and confirm they are identical or that every difference is intended.

If any gate fails: log it verbatim as a failed attempt (`Attempt N`), analyze, adjust, and rerun the whole gate. Do not narrow tests to get green. After three failed attempts, stop and ask the student for direction.

## 4. Self-review

Read the final diff (`git diff <base_sha> -- <production paths> <changelog>`) as a skeptical reviewer: does it handle the whole input class, edge cases, and alternative forms? List remaining limitations honestly.

## 5. Commit and checkpoint

Commit separately: `Fix <short symptom> (#<N>)` (source + changelog), then `Add validation tests for #<N>` (tests + evidence). Do not push; in loop mode, push both commits to the PR branch and record `ready` after the checkpoint comment, without marking the PR ready. Checkpoint per conventions with a before/after table (test -> base result -> patched result). Screenshots to suggest: red-then-green run, the diff, any failed attempt and its correction, the full-suite summary. Recommend `cs593-hw3-submit-report`.
