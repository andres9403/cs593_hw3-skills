---
name: cs593-hw3-compare
description: CS593 HW3 - compare the single-agent run (manual phase skills) with the adversarial-loop run (gh-pr-pipeline cs593-hw3 profile) of the same issue and base, using the pre-registered rubric - cross-test both fixes against both test sets, audit blinding, tabulate process and human-effort measures from both logs, and write the comparison into HW3.md and the report.
license: MIT
metadata:
  author: CS593 HW3 skills
---

# CS593 HW3 Compare Two Runs

Read [conventions](../cs593-hw3-conventions/SKILL.md) and the [pre-registered rubric](references/rubric.md). Fill in the rubric; do not redesign it. Write all output on the **submission branch** (run 1's branch). Run 2's branch and PR stay untouched. Evidence uses the prefix `60-69`.

## 1. Inputs and preconditions

- **Run 1:** the submission branch (e.g. `hw3/issue-<N>`) and its `hw3/`.
- **Run 2:** the loop PR or branch, its `hw3/`, and the pipeline state (`gh-pr-pipeline status <issue-url> --json` and its history).
- Both runs must start from the same `base_sha`. Check this. If they don't, stop.
- Record each run's skills-repo commit and author/reviewer models.
- Run 2 should be at `ready_to_merge`. If it stopped or was capped, compare it as is, and state that.

## 2. Blinding audit (do this before reading run 2's results)

Search run 2's diff, commit messages, `hw3/` tree, PR comments, and reviews for run 1's identifiers:
- the run 1 branch name (as a whole word; the loop's `-loop` suffix doesn't count);
- run 1's commit SHAs (short and full);
- run 1's evidence file names and distinctive diag script names;
- the phrase "run 1".

Report every hit, with its location, in `60-compare-blinding.txt`. A hit is a validity threat to state in the report. It is not a reason to drop the comparison. Identical production lines in both fixes are expected when both fixes are correct. Note them under A6; they don't count as a blinding hit.

## 3. Outcome measures (A1-A7)

1. Make separate scratch clones at each run's head and at `base_sha`. Build the environment as `context.md` describes, and confirm the import identity each time.
2. Extract each run's production diff (`git diff <base_sha>..<head> -- <production paths>`) and test file. If both runs used the same test-file name, copy one under a distinct name, e.g. `test_issue_<N>_run2.py`.
3. Run the 3x3 grid. Use production source from {base, run 1 fix, run 2 fix} and test sets from {run 1 tests, run 2 tests, full suite}. Save each cell's summary to `61-compare-grid.txt`.
4. Inspect every cross failure. Decide whether it is a defect in the fix or a test expectation that departs from the documented contract. Use the contract and an executed observation (render, run) to decide, not either run's opinion.
5. Run the union of both runs' matrices, the issue example, and the earlier-fix scenarios (A4, A5) on both fixes (`62-compare-coverage.txt`).
6. Record fix size and locus (`--numstat`, functions touched), and lint/type results (`63-compare-static.txt`).

## 4. Process and cost measures (B1-C3)

Count from the logs and the pipeline history; do not estimate. Each count cites the log headings or history entries it came from. When a measure is undefined for a run, for example reviewer findings in run 1, write `n/a` and say why. Split human interventions into decisions (continue/approve/accept) and technical hints, and quote each hint.

## 5. Write up

1. Write `hw3/comparison/comparison.md` on the submission branch. It contains:
   - the filled rubric tables, with sources;
   - the cross-test grid;
   - the blinding audit;
   - validity threats (D);
   - a short factual summary: what each approach caught, missed, and cost.
2. Add a "Run 1 vs Run 2" section to `HW3.md`, with the commands to reproduce the grid from a fresh clone. Verify them in a fresh clone.
3. Add report section **5. Single agent vs adversarial loop** to `hw3/report/report.md`, then rebuild the PDF. Mark the student's interpretation as `TODO(student)`: which approach they would use and why, and what the reviewer contributed beyond the author's own gate. Do not write those opinions yourself.
4. Append a `### [Comparison] ...` entry to `hw3/agent-log.md`. Commit on the submission branch.

## 6. Publish (ask first)

Show the commits, and get explicit approval before pushing the submission branch. If the fork's default branch was switched away for blinding, ask whether to restore it now (`gh repo edit <fork> --default-branch <submission branch>`). Graders land on the default branch. Do not merge, close, or edit run 2's PR.

Return the comparison path, the grid summary, the blinding result, the validity threats, and the remaining `TODO(student)` items.
