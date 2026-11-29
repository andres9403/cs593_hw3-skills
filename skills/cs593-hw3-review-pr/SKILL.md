---
name: cs593-hw3-review-pr
description: CS593 HW3 loop mode - as the reviewer agent, adversarially review the current phase (reproduce, root cause, or fix) of the student's HW3 pull request in their fork by re-running its claims on the exact head and trying to break them, then post one COMMENT review with a verdict and record the pipeline transition. Does not edit the branch.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-review-pr) for CS593 HW3
---

# CS593 HW3 Adversarial PR Review

Read [conventions](../cs593-hw3-conventions/SKILL.md), especially **Loop mode**, and `hw3/context.md` at the PR head. You are the reviewer: a different agent from the author, with no access to the author's reasoning beyond what the PR contains. Your job is to find where the current phase's claims are wrong, incomplete, or unsupported. Restating them is not a review. Write nothing to the branch.

## 1. Establish the reviewed change

1. Resolve the PR (from the pipeline state or the prompt), its head SHA, and the phase being reviewed: the latest `<!-- cs593-hw3:phase=<N>:head=<sha> -->` comment, or the pipeline phase. Stop as `blocked` if they disagree with the head.
2. Check the frame. The PR must be in the fork, and its base must be `pr_base`, which must resolve to `base_sha` (`gh api repos/<fork>/commits/<pr_base> -q .sha`). A PR against `upstream` or a moved base is a **Blocking** integrity finding.
3. Look for an earlier review of this exact head: `<!-- cs593-hw3-review:phase=<N>:round=<k>:sha=<SHA> -->`. If one exists, report it and record no new verdict.
4. Clone the exact head into scratch space outside every checkout (`git clone --no-checkout <fork> <scratch> && git -C <scratch> checkout <SHA>`). Fetch `base_sha` there. Build the environment `context.md` describes, and confirm the code under test is imported from the scratch clone before trusting any result.

## 2. Integrity audit (every phase)

- **Scope of the diff** (`git diff <base_sha>...<SHA> --stat`):
  - Phase 1 touches tests and `hw3/` only.
  - Phase 2 touches `hw3/` (and the test file only to add probes); production source must equal the base.
  - Phase 3 may touch production source, the changelog, tests, and `hw3/`.
  - Unrelated files, vendored code, and dependency bumps are findings.
- **Provenance.** Search the diff, the log, and the diag scripts for later upstream versions, fix PRs, or copied patches (integrity limits 1-3). Any hit is Blocking.
- **Blinding.** Check that `hw3/evidence/00-blinding-refs.txt` exists. Search the diff, the log, and the commit messages for other `hw3/*` branch names, foreign commit SHAs, and references to an earlier attempt. Any trace is Blocking (conventions, Blinding). Do not read other runs yourself either.
- **Evidence honesty.** Re-run at least two evidence-producing commands the phase cites and compare them with the committed `hw3/evidence/*` files. Choose the most consequential ones. A mismatch you cannot explain by environment is Blocking (limit 5). Log entries that describe tests which were never committed or run are findings.

## 3. Attack the phase

**Phase 1 (reproduce).**
- Run `test_file` on the head with production source at `base_sha`. Each reproduction must fail **at its assertion, for the reported reason**; read the failure messages. Controls must pass.
- Challenge the expectations against the documented contract (docstring/docs at the base). Look for an input where the test expects something the contract does not promise.
- Try to find a smaller trigger than the author's minimal case, and a sibling input that should fail but is not covered.
- Flag tautological, membership-only, or environment-dependent assertions.

**Phase 2 (root cause).**
- Re-run the diag scripts. Verify the cited `path:line` against `base_sha`, and verify the history claims with `git show`/`git blame` (only up to `base_sha`).
- Design **your own** probe that could falsify the diagnosis. For example, instrument a different point, or craft an input the mechanism says must fail or must pass that the author did not list. Run it.
- Check that each REFUTED hypothesis was refuted by execution.
- If an alternative mechanism explains the evidence equally well, raise it as a `Question` or `Blocking`.

**Phase 3 (fix).**
- Re-run the gate independently: reproduction tests green; the full suite compared with the baseline counts; non-vacuity, by reverting only the fix in your scratch clone.
- Then attack. Generate counterexamples from the root cause's input class and its near-misses, compositions with neighbouring features, and alternative syntactic forms. Compare base and patched behaviour on them through an observable path (run, render, execute).
- Check that the fix removes the mechanism rather than suppressing the symptom.
- Check that the oracle is independent of the code under test.
- Check that changelog, linters, and type checks are clean.
- Every counterexample you find is a Blocking finding, with a ready-to-run reproduction command.

## 4. Findings

Keep an inventory. Each item has a stable slug, a severity, a location (`path:line` at the head), the evidence (exact command plus a short output excerpt), the consequence, and the required behaviour.
- `Blocking`: wrong or unsupported claim, a test that does not fail for the reported reason, an integrity or evidence problem, a counterexample to the fix, or a regression.
- `Nonblocking`: a useful improvement, for example a missing near-miss, a log gap, or style.
- `Question`: a material uncertainty the author must resolve.

Describe the remedy as a requirement ("`f(x)` must return ... for input ..."). Do not write production-code patches. Do not report something you did not check; say what you could not check instead. Praise only what you verified.

## 5. Publish and record

Recheck that the head has not moved. Post **one** review with `gh pr review <PR> --comment --body-file <file>`, using the `COMMENT` event as required by the conventions. The body contains:
- `Verdict: CHANGES | CLEAN | BLOCKED` and the sentinel `<!-- cs593-hw3-review:phase=<N>:round=<k>:sha=<SHA> -->`;
- the checks you ran, with the environment and import identity;
- the findings, each under a heading followed by `<!-- cs593-hw3-review:finding=<slug> -->`;
- what you could not verify.

Read the review back with `gh api` to confirm it was stored. Then record exactly one driver transition:
- `changes` for any finding, including only Nonblocking ones;
- `clean` only when there are none;
- `blocked` when the review could not be completed (say why).

Return the review URL, the reviewed SHA, the verdict, the counts by severity, and the most consequential finding.
