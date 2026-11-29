---
name: cs593-hw3-reproduce
description: CS593 HW3 Part 1 - for a given GitHub issue and base version in an already-cloned repository, set up the base, map the relevant components, analyze the issue, and land failing reproduction tests in the project's own test framework with captured evidence. Does not diagnose the root cause or edit production source.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-triage-issue) for CS593 HW3
---

# CS593 HW3 Part 1: Explore and Reproduce

Read [conventions](../cs593-hw3-conventions/SKILL.md) first; its integrity limits and log protocol are binding. This phase must end with tests that **fail on the unmodified base for the reported reason**, integrated into the project's test suite, plus logged evidence. Do not modify production source.

Inputs: the issue (URL or `owner/repo#N`) and the base version are required; ask for any that is missing. The clone path is optional. **Do not clone**: the repository already exists locally.

## 1. Set up a faithful base

1. Locate the clone: the given path, else the cwd, if its remotes point to `upstream` or a fork of it. If none is found, stop and ask.
2. Preflight and log:
   - `git remote -v`: expect the student's fork as `origin`; add `upstream` only if no remote points to it.
   - `git status --porcelain`: if dirty, stop and ask; never stash, reset, or discard the student's work.
   - Ensure the base exists locally: `git rev-parse -q --verify <base_ref>^{commit} || git fetch upstream tag <base_ref> --no-tags` (or fetch the commit).
   - Reuse an existing `hw3/issue-<N>` branch after inspecting `git log --oneline <base_ref>..hw3/issue-<N>`; otherwise `git switch -c hw3/issue-<N> <base_ref>`.
   - Loop mode: the clone is the pipeline's managed worktree, detached at `origin/<pr_base>`. Confirm that `HEAD` equals `base_sha`, then `git switch -c hw3/issue-<N>-loop` (or another unused `hw3/issue-<N>-<suffix>`). Do not reuse a branch that already holds a submission. Write `00-blinding-refs.txt` (conventions, Blinding) and never read the refs it lists, other than your own and `pr_base`.
3. Write `hw3/context.md` with every key from the conventions table.
4. Discover `test_cmd` and set up the environment per the conventions; exclude env dirs via `.git/info/exclude`. Verify the code under test resolves to the clone and reports the base version.
5. Run the existing suite once and save `01-setup-baseline-suite.txt`. Note pre-existing failures/skips; they are the regression baseline for Part 3.

## 2. Understand the repository (proportionally)

Build a short component map, not a tour of everything. Start at the public entry point named in the issue (`target`) and follow real calls and imports:

- How input flows to `target` (e.g. parsing -> intermediate representation -> analysis/output); inspect real intermediate values for the issue's input.
- The module implementing `target` and whatever it delegates to; note machinery it shares with other features, because a later fix there can affect them too.
- Existing tests that pin this behavior (`grep` the test tree for `target`).

Log which files the agent opened and why, including dead ends. Write the map (5-15 lines: file -> role -> relevance) into the log; it feeds report section 1.

## 3. Understand the issue

Read the issue **body** (`gh issue view <N> -R <upstream>`). If reading comments, skim for symptoms only and skip proposed diffs (integrity limit 2). Record:

- Observed vs. expected behavior for the reporter's example, stated once.
- Triggering conditions, affected versions, and any suspected cause the reporter names (inspect it only within integrity limit 3).
- The documented contract of `target` (docstring, docs). Derive expectations from that contract, not from the reporter's assertion alone, and write them down **before** running anything. Note inputs where the reporter's wish and the contract could disagree.

## 4. Reproduce

1. Run the reporter's example as a script in `hw3/diag/` and capture its output.
2. Write tests in the project's framework and style (fixtures, helpers, assertion idioms). Default `test_file`: a dedicated `test_issue_<N>` file in the test tree, which keeps the diff obvious; adding to an existing test module is acceptable - pick one and log why. Update `hw3/context.md`.
3. Minimum reproduction set, each a separate test with exact assertions on the full result (not only membership checks):
   - the reporter's example;
   - the smallest input that still triggers the defect;
   - at least one variant that distinguishes the claimed defect from neighbouring behavior, chosen after inspecting intermediate values.
   Tests that already pass on the base are useful **controls** but do not count as reproductions; label them.
4. Run only the new tests, saving `02-repro-red-on-base.txt`. Confirm each red test fails at the **assertion**, for the reported reason - not from an import, collection, or setup error.
5. Optional oracle: if the issue reports a regression, run the example against the last good release in a scratch environment outside the clone (`03-repro-oracle.txt`), noting the conventions' limitation.

## 5. Commit and checkpoint

Commit the tests and `hw3/` as one commit, `Add failing reproduction tests for #<N>`, saying in the body that they are expected to fail. Do not push. Loop mode: push the branch to `origin` and open **one draft PR in the fork** against `pr_base`, titled `[HW3] <issue title>`. Name the issue only as a code span (conventions, Loop mode), add the PR URL to `context.md` as `pr`, and record `ready --pr <url>`.

Checkpoint per conventions. Screenshots to suggest: the reporter example's wrong output, the red test run, the component map. Then recommend `cs593-hw3-root-cause`.
