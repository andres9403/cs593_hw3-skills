---
name: cs593-hw3-submit-report
description: HW3 Part 4 - package the Jinja issue 2069 fix for submission - write the repository README, publish to a public GitHub repo that preserves the 3.1.6 base commit (with the student's approval), and draft the reflection report PDF from the evidence log with screenshot slots.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-issue-to-pr publication, explain-pr-to-me) for HW3
---

# HW3 Part 4: Submission and Reflection Report

Read [HW3 conventions](../cs593-hw3-conventions/SKILL.md). Require the Part 3 validation gate to be green in the log; if not, route back to `cs593-hw3-fix-validate`. Due: 2026-11-29 23:59 ET on Brightspace (PDF + public repo URL).

## 1. README

Add `HW3.md` at the repo root and prepend a short banner to `README.md` linking to it (keep the upstream README otherwise intact). `HW3.md` must let a grader reproduce everything from a fresh clone:

- Purpose, issue link, base tag and commit SHA, branch name, and `git diff <base-sha>..HEAD --stat` showing the changed files.
- Environment setup (Python version used, `uv`/`venv` commands, `requirements/tests.txt`, editable install, import-identity check).
- Reproduce the original failure: check out the library source from the base, e.g. `git checkout <base-sha> -- src/`, then `python -m pytest tests/test_issue_2069.py -v`; state which tests are expected to fail and why. Then restore with `git checkout HEAD -- src/` and run again to see them pass.
- Run validation and regression tests; expected summary counts copied from the real evidence files.
- Map of `hw3/` (log, evidence, diag) and of the commits.
- Tooling: link to the skills repository used to drive the agent (`https://github.com/andres9403/cs593_hw3-skills`) and the skill invoked for each part.

Verify every command in `HW3.md` by running it in a fresh clone of the local branch (`git clone <clone> <scratch>`), not just in the working tree.

## 2. Publish (outward-facing: ask first)

Show the student the commit list (`git log --oneline 3.1.6..HEAD`) and get explicit approval before any push. The clone's `origin` is already the student's fork: push `git push -u origin hw3/issue-2069` and, with approval, set it as the fork's default branch (`gh repo edit <owner>/<repo> --default-branch hw3/issue-2069`) so the grader lands on the work; the branch already contains the full 3.1.6 history. Only if `origin` is not a fork the student owns, ask before creating one (`gh repo fork pallets/jinja --clone=false`). Confirm the repo is public and the base commit is reachable (`gh api repos/<owner>/<repo>/commits/<base-sha>`). Never open a PR against pallets/jinja.

## 3. Reflection report

Draft `hw3/report/report.md` and build `report.pdf` with `pandoc report.md -o report.pdf --pdf-engine=xelatex` (fall back to LibreOffice/HTML if needed). Write from `hw3/agent-log.md` and evidence files only - every claim cites an evidence file, commit, or log entry. Required structure:

1. **Repository understanding and bug reproduction** - relevant components (component map), the bug, how the agent explored (files opened, detours), reproduction tests and red output.
2. **Bug localization and root cause** - the code (file:lines at 3.1.6), the mechanism, relation to #1665; the hypothesis list including refuted ones; incorrect assumptions, irrelevant code visited, guidance the student had to give.
3. **Patch and validation** - the diff summary and why it is correct; how the patch was generated/refined (failed attempts); before/after test table; matrix and oracle results; non-vacuity; full-suite comparison; remaining limitations.
4. **Reflection on agent performance** - what it did well, where it struggled, interventions (quote prompts from the log), premature success claims and how they were caught, an estimate of human effort, and what this suggests about agents maintaining unfamiliar code.

Insert screenshot slots as `![<what it shows>](screenshots/NN-<name>.png)` followed by one sentence on what it demonstrates, drawn from the `📸` suggestions in the log. Produce a checklist of screenshots the student still has to capture; do not fake screenshots with rendered text. The student's own judgments (e.g. how much they trusted the agent) are theirs: mark such passages `TODO(student)` instead of inventing opinions.

## 4. Final check

Confirm: public repo URL opens; base commit reachable; `HW3.md` commands verified; tests red on base and green on fix; report sections 1-4 present; screenshot checklist delivered; no content from upstream fixes. Return the repo URL, PDF path, and remaining student TODOs.
