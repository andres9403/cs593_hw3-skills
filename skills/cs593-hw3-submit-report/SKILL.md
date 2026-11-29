---
name: cs593-hw3-submit-report
description: CS593 HW3 Part 4 - package a validated bug fix for submission - write the repository README, push the work branch to the student's public fork preserving the base commit (with approval), and draft the reflection report PDF from the evidence log with screenshot slots.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-issue-to-pr publication, explain-pr-to-me) for CS593 HW3
---

# CS593 HW3 Part 4: Submission and Reflection Report

Read [conventions](../cs593-hw3-conventions/SKILL.md) and `<clone>/hw3/context.md`. Require the Part 3 validation gate to be green in the log; if not, route back to `cs593-hw3-fix-validate`. Loop mode: run this skill by hand after the pipeline reaches `ready_to_merge`, on the PR branch. Add a review-rounds table to `HW3.md` and to report section 4: phase, round, findings by severity, who was right, and links to the review and verify comments. Merging the PR into `pr_base` is optional and the student's decision. Ask for the due date and submission channel if they are not in the context file.

## 1. README

Add `HW3.md` at the repo root and prepend a short banner to `README.md` linking to it (keep the upstream README otherwise intact). `HW3.md` must let a grader reproduce everything from a fresh clone:

- Purpose, issue link, `base_ref` and `base_sha`, branch name, and `git diff <base_sha>..HEAD --stat`.
- Environment setup (runtime version used, env creation and install commands, import/build-identity check).
- Reproduce the original failure: restore production source from the base, e.g. `git checkout <base_sha> -- <production paths>`, run the `test_file`, state which tests are expected to fail and why; then restore with `git checkout HEAD -- <production paths>` and rerun to see them pass.
- Run validation and regression tests, with expected summary counts copied from the real evidence files.
- Map of `hw3/` (context, log, evidence, diag) and of the commits.
- Tooling: link to the skills repository used to drive the agent (`https://github.com/andres9403/cs593_hw3-skills`) and the skill invoked for each part.

Verify every command in `HW3.md` in a fresh local clone of the branch (`git clone <clone> <scratch>`), not just in the working tree.

## 2. Publish (outward-facing: ask first)

Show the student `git log --oneline <base_sha>..HEAD` and get explicit approval before any push. If `origin` is the student's fork, `git push -u origin hw3/issue-<N>` and, with approval, make it the default branch (`gh repo edit <origin> --default-branch hw3/issue-<N>`) so the grader lands on the work; the branch contains the full base history. If `origin` is not a fork the student owns, ask before creating one (`gh repo fork <upstream> --clone=false`). Confirm the repo is public and `base_sha` is reachable (`gh api repos/<origin>/commits/<base_sha>`). Never open a PR against `upstream`.

## 3. Reflection report

Draft `hw3/report/report.md` and build the PDF with `pandoc report.md -o report.pdf --pdf-engine=xelatex` (fall back to LibreOffice/HTML if needed). Write from `hw3/agent-log.md`, `hw3/checkpoints/`, and the evidence files only - every claim cites an evidence file, commit, or log entry. Structure:

1. **Repository understanding and bug reproduction** - relevant components (component map), the bug, how the agent explored (files opened, detours), reproduction tests and red output.
2. **Bug localization and root cause** - the code (path:lines at base), the mechanism, relation to earlier changes; the hypothesis list including refuted ones; incorrect assumptions, irrelevant code visited, guidance the student had to give.
3. **Patch and validation** - diff summary and why it is correct; how it was generated/refined (failed attempts); before/after test table; matrix and oracle results; non-vacuity; full-suite comparison; remaining limitations.
4. **Reflection on agent performance** - what it did well, where it struggled, interventions (quote prompts from the log), premature success claims and how they were caught, an estimate of human effort, what this suggests about agents maintaining unfamiliar code.

Insert screenshot slots as `![<what it shows>](screenshots/NN-<name>.png)` followed by one sentence on what it demonstrates, drawn from the `📸` suggestions in the log. Produce a checklist of screenshots the student still has to capture; never fake screenshots with rendered text. The student's own judgments are theirs: mark them `TODO(student)` instead of inventing opinions.

## 4. Final check

Confirm: public repo URL opens; `base_sha` reachable; `HW3.md` commands verified; tests red on base and green on fix; report sections 1-4 present; screenshot checklist delivered; no content from upstream fixes. Return the repo URL, PDF path, and remaining student TODOs.
