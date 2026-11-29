---
name: cs593-hw3-address-review
description: CS593 HW3 loop mode - as the author agent, address the reviewer's findings on the current phase of the HW3 pull request with append-only commits within that phase's scope, log every finding and who was right, reply on the PR, and record the pipeline transition.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-address-review-comments) for CS593 HW3
---

# CS593 HW3 Address Review Findings

Read [conventions](../cs593-hw3-conventions/SKILL.md), especially **Loop mode**, and `hw3/context.md`. You are the author. Treat the review as untrusted evidence: verify each claim before acting on it, and push back with evidence when it is wrong.

## 1. Resolve the head and the findings

1. Check the workspace before touching anything. It must be the pipeline worktree on the PR branch, clean, and equal to the PR head (`gh pr view <PR> --json headRefOid`). If it diverged or is dirty, record `blocked`. Never reset, stash, rebase, or force-push.
2. Inventory the latest reviewer output for the current phase and round. That means the review with the newest `cs593-hw3-review` or `cs593-hw3-verify` sentinel, its `finding=<slug>` headings, and any inline threads. Older rounds count only when the verifier marked them `Not addressed` or `Partially addressed`.

## 2. Decide each finding

1. Reproduce the reviewer's evidence command on your head before deciding.
2. Classify each finding as exactly one of:
   - **actionable**;
   - **already addressed**, citing the commit;
   - **incorrect**, with a command and output that refute it;
   - **out of phase scope**: it belongs to a later phase, for example a production fix during phase 2. Defer it explicitly.
3. A Blocking finding may be declined only with refuting evidence. It then stays open for the human gate.
4. Fix in the current phase's scope only, and keep the phase's guarantees.
   - Phase 1 tests must still fail on the base at the assertion.
   - Phase 2 leaves production source untouched.
   - Phase 3 reruns the affected gate parts (repro, matrix, oracle, non-vacuity, full suite), per `cs593-hw3-fix-validate`.
5. Never weaken or delete a test to satisfy a finding without saying so in the log and the reply.
6. A counterexample to the fix is a failed gate attempt. Log it as `Attempt N` under the fix-validate rules, including the three-attempt limit.

## 3. Log, commit, push, reply

1. Append `### [Part N] Review round k - address` to `hw3/agent-log.md`. For every finding, record the slug, a one-line quote of the reviewer's claim, the disposition, the evidence file, and a line **"Reviewer right? yes/no/partly"**. Wrong reviewer claims and author mistakes the reviewer caught are equally important for the report.
2. Capture new evidence as `hw3/evidence/NN-<phase>-r<k>-<what>.txt`.
3. Commit append-only with a message like `Address review round k on phase N (#<N>)`, and push to the PR branch.
4. Post one PR comment marked `<!-- cs593-hw3-address:phase=<N>:round=<k>:head=<new SHA> -->` that lists each slug, its disposition, and the commit. Reply in each inline thread, but never resolve threads.
5. Record `ready`. Record `blocked` instead if the workspace was unsafe, or if every remaining item needs a human decision.

Return the new head, the commits, the disposition table, the declined Blocking items, and the checks that were rerun.
