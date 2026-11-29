---
name: cs593-hw3-verify-review
description: CS593 HW3 loop mode - as the reviewer agent, check on the exact new head whether the author's response resolved each review finding for the current phase without breaking that phase's guarantees, post one COMMENT outcome, and record whether another review round is justified. Read-only on the branch.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-verify-review-resolution) for CS593 HW3
---

# CS593 HW3 Verify Review Resolution

Read [conventions](../cs593-hw3-conventions/SKILL.md), especially **Loop mode**. You are the reviewer. Assess the existing findings at the new head; do not start a fresh review. Never commit, push, or resolve threads.

## 1. Inventory

1. Resolve the PR, the current head, the reviewed SHA from the latest `cs593-hw3-review` sentinel, and the commits since then.
2. Collect every finding slug from the review rounds of the current phase, together with the author's disposition comment (`cs593-hw3-address`). A missing disposition counts as `Not addressed`.
3. Treat the author's "addressed" or "incorrect" claims as claims to check, not as facts.

## 2. Verify on the exact head

1. Use a fresh scratch clone at the head, as in `cs593-hw3-review-pr` §1. Confirm the import identity before trusting results.
2. For each finding, re-run its original evidence command, plus any command the author offered as a refutation. Then classify it with evidence as:
   - `Addressed`;
   - `Partially addressed`, naming the missing part;
   - `Not addressed`;
   - `Not applicable`, when the premise is refuted. Say who was right.
3. Re-check the phase invariants the new commits could have broken:
   - Phase 1: tests still fail on `base_sha`, at the assertion.
   - Phase 2: production source still equals the base.
   - Phase 3: the repro and matrix tests are green, non-vacuity still holds, and the full suite matches the baseline.
4. Check that the diff scope and the integrity audit still pass.
5. A new defect introduced by the address commits is a new finding. It justifies another round; do not fold it into an old item.

## 3. Publish and record

Post one review with `gh pr review <PR> --comment`, marked `<!-- cs593-hw3-verify:phase=<N>:round=<k>:sha=<SHA> -->`, with these numbered sections:

1. Overall assessment
2. Finding-by-finding status
3. Checks run (commands and environment)
4. Remaining issues, including declined Blocking items for the human
5. Another review round justified? Start with `No`, `Targeted`, or `Full`, and give a reason.
6. Recommended next action

Read it back to confirm it was stored. Then record exactly one driver transition:
- `clean`: every finding is Addressed or Not applicable, and the phase invariants hold;
- `review`: another round is justified (the driver enforces the cap and sends a capped loop to the human);
- `blocked`: verification could not be completed.

Do not ask for another round over ever-smaller Nonblocking refinements. Prefer `clean` and list them for the human.

Return the review URL, the verified SHA, the status table, and the transition you recorded.
