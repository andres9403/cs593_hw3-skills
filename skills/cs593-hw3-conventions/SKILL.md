---
name: cs593-hw3-conventions
description: Shared rules for the CS593 HW3 bug-fixing workflow on any repository and GitHub issue - task context file, integrity limits, workspace layout, evidence log, human checkpoints, and the optional adversarial PR loop (author and reviewer agents). Read with any cs593-hw3-* phase skill; it does not authorize an action by itself.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-workflow-conventions) for CS593 HW3
---

# CS593 HW3 Conventions

Shared policy for `cs593-hw3-reproduce`, `cs593-hw3-root-cause`, `cs593-hw3-fix-validate`, and `cs593-hw3-submit-report`. The workflow fixes **one reported bug in an unfamiliar, already-cloned repository, starting from a fixed base version**, and grades the **process** as much as the patch: the student must later show, with screenshots, how the agent explored, guessed, erred, and corrected itself. Every rule below serves either academic integrity or that evidence trail. Nothing here is specific to one project or issue.

## Task context

`cs593-hw3-reproduce` resolves these parameters once and writes them to `<clone>/hw3/context.md`; later phases read that file instead of asking again. Ask the student only for values that cannot be derived.

| Key | Source | Example |
|---|---|---|
| `issue` | student (required): URL or `owner/repo#N` | `https://github.com/org/proj/issues/123` |
| `upstream` | derived from the issue URL | `org/proj` |
| `base_ref` | student (required): the mandated starting tag/commit | `v2.4.1` |
| `base_sha` | `git rev-parse <base_ref>^{commit}` | `abc1234...` |
| `clone` | student path, else cwd if it is a clone of `upstream` or a fork of it | `~/proj` |
| `origin` | `git remote get-url origin` (student's fork, the submission repo) | `me/proj` |
| `branch` | `hw3/issue-<N>` | `hw3/issue-123` |
| `test_cmd` | repository docs/CI (see Execution) | `python -m pytest -v --tb=short` |
| `test_file` | chosen in Part 1 per repo conventions | `tests/test_issue_123.py` |
| `target` | the public function/command/behavior the issue is about | `pkg.module.func()` |
| `mode` | `manual` (default) or `loop` (driven by `gh-pr-pipeline --profile cs593-hw3`) | `loop` |
| `pr_base` | loop mode: fork branch pinned at `base_sha` that the PR targets | `hw3/base-v2.4.1` |
| `pr` | loop mode: the single draft PR in the fork, once opened | `https://github.com/me/proj/pull/1` |

Also record any assignment-specific constraints the student states (forbidden versions, deadlines, required file locations).

## Integrity limits (never relax these)

1. Start from `base_ref`. Never install, vendor, or diff against a newer release or the default branch to obtain behavior, and never "fix" by upgrading.
2. Do not look at upstream fixes. Do not open later versions of the affected source on the default branch, PRs or commits that reference the issue, forks' patches, or patches pasted in issue comments, blog posts, or Q&A sites. The student's fork's default branch may be newer than `base_ref`: never read source from it. If such content is encountered by accident, stop reading, record it in the log, and tell the student.
3. Allowed history: the issue body, git history **up to and including `base_sha`** (`git log`, `git blame`, `git show`), and issues/PRs that were merged before `base_ref` (e.g. a change the reporter suspects caused a regression). Understanding what a change did is investigation; copying a later fix is not.
4. Allowed oracle: an *older* release in a separate throwaway environment may be used to compare behavior, never as code to copy. An older release is not ground truth; it may have its own bugs.
5. Never fabricate evidence: no invented outputs, no staged "mistakes", no claim that a test ran when it did not. If the agent was wrong, the log says so plainly; if it was right the first time, the log says that too.

## Workspace layout

```
<clone>/                       # student's existing clone; branch hw3/issue-<N> from base_ref
  <env dir>/                   # project env, excluded via .git/info/exclude
  hw3/
    context.md                 # task context (above)
    agent-log.md               # chronological process journal
    evidence/                  # captured command outputs, NN-<phase>-<what>.txt
    diag/                      # diagnostic scripts
    checkpoints/part<N>.md     # verbatim checkpoint report of each phase
  <test_file>                  # reproduction + validation tests in the repo's own test framework
```

Keep any oracle environment **outside** the clone. `hw3/` is committed so graders can trace the process.

## Evidence log protocol

Append to `hw3/agent-log.md` at every meaningful step, newest last:

```markdown
### [Part N] <short title> - <YYYY-MM-DD HH:MM>
- **Action:** what was run/read (exact command or file:line).
- **Observation:** the decisive output, quoted briefly; full output in hw3/evidence/<file>.
- **Hypothesis / decision:** current belief and why; mark `REFUTED` / `CONFIRMED` when later tested.
- **Agent misstep?** yes/no - if yes, what was wrong and what corrected it (execution feedback, student hint, re-reading code).
- **Screenshot:** suggested capture for the report (or "none").
```

Capture output with `<cmd> 2>&1 | tee hw3/evidence/NN-<phase>-<what>.txt` and record `git rev-parse --short HEAD` plus whether the tree was dirty. Prefixes: `01-19` Part 1, `20-29` Part 2, `30-39` Part 3, `40-49` Part 4. Record student interventions verbatim (quote the prompt): the report must say how much human guidance was needed.

## Human checkpoints

Each phase ends at a checkpoint:

1. Summarize in at most ten lines what was established, with evidence file paths.
2. List `📸 Screenshot now:` items - the views the student should capture before continuing.
3. List open doubts honestly (what is unverified, what might be wrong).
4. Save the checkpoint message verbatim to `hw3/checkpoints/part<N>.md` (header: skill, branch, commit, date) and commit it with the phase's other files, so the report can quote it.
5. Stop. Do not start the next phase until the student says so. Never declare the bug "fixed" before `cs593-hw3-fix-validate` has passed its full gate.

## Execution conventions

- Discover how the project builds and tests from its own sources, in this order: CONTRIBUTING/README/docs, CI workflows (`.github/workflows`), task runners (`tox.ini`, `noxfile.py`, `Makefile`, `package.json`, `Cargo.toml`, ...), pinned requirement files. Record the chosen `test_cmd` and why.
- Create an isolated environment inside the clone (e.g. `.venv` via `uv`/`venv`, `node_modules` via the lockfile) without touching global installs. Verify the code under test is imported/built **from the clone** (e.g. print the module's `__file__` and version) before trusting any result.
- Keep edits inside the clone; do not touch other checkouts. Commit only when the active phase says so. Pushing is outward-facing and needs the student's explicit go-ahead. Never open a PR against `upstream`.
- Follow the project's style and tooling (formatters, linters, type checkers, changelog format) for any change.

## Loop mode: adversarial PR review

The same phases can run as an adversarial loop on **one PR in the student's
fork**: an *author* agent (Codex) runs each phase skill and pushes it, a different
*reviewer* agent (Claude) attacks the result, the author addresses the findings,
and the reviewer verifies them. `gh-pr-pipeline start <issue-url> --profile
cs593-hw3 --pr-repo <fork> --base <pr_base>` drives it and owns the stage order,
the review-round cap (default 3), and both human gates after every phase. Loop
mode is active when the launch prompt names the `cs593-hw3` profile or
`hw3/context.md` says `mode: loop`. Without either, everything above applies
unchanged.

| Stage | Agent | Skill | Records with the driver |
|---|---|---|---|
| implement, phase 1-3 | author (Codex) | `cs593-hw3-reproduce`, `-root-cause`, `-fix-validate` | `ready` (`--pr` on phase 1), or `stop` |
| review | reviewer (Claude) | [`cs593-hw3-review-pr`](../cs593-hw3-review-pr/SKILL.md) | `changes` for any finding, `clean` for none, `blocked` |
| address | author (Codex) | [`cs593-hw3-address-review`](../cs593-hw3-address-review/SKILL.md) | `ready` or `blocked` |
| verify | reviewer (Claude) | [`cs593-hw3-verify-review`](../cs593-hw3-verify-review/SKILL.md) | `clean`, `review` (another round), or `blocked` |

**Authorization.** Starting the pipeline authorizes, for this issue only:
append-only pushes to `hw3/issue-<N>[-suffix]` on `origin`; one draft PR in the
fork against `pr_base`; reviews, comments, and replies on that PR. It does not
authorize anything on `upstream` (no PR, comment, review, or reaction), merging,
force-pushing, marking the PR ready, resolving threads, or changing the default
branch. Those stay with the student and `cs593-hw3-submit-report`.

**Prerequisites (student, once).**
1. Pin the base in the fork: `git push origin <base_sha>:refs/heads/hw3/base-<base_ref>`.
2. Run `start` without `--run`, then create the project environment inside the
   managed worktree it prints. The driver restricts Codex's network to GitHub, so
   the author cannot install dependencies or older releases from package indexes.
   An oracle release needs a scratch environment prepared by the student or run by
   the reviewer.
3. Continue with `gh-pr-pipeline run <issue-url>`.

**Rules for every loop-mode stage.**
- Verify before the first push that `origin/<pr_base>` resolves to `base_sha`;
  otherwise stop and report. Never target `upstream`.
- Do not create cross-references on `upstream`. Write the issue as a code span
  (`` `https://github.com/<upstream>/issues/<N>` ``), never as a bare link or
  `owner/repo#N`, in commits, the PR, and comments. Plain links and `#N`
  references notify the upstream issue.
- The author's branch is author-owned. The reviewer never commits or pushes. It
  works in a scratch clone of the exact PR head outside every checkout, and its
  evidence lives in its review body.
- The reviewer judges the PR, not the author's narrative. Every finding cites a
  command it ran on the reviewed head, or a concrete `path:line`. The reviewer
  describes the required behaviour but does not write production patches for the
  author.
- Both roles obey the integrity limits. A reviewer that cites a later upstream fix
  commits the same violation as an author that copies one.
- Both agents push with the same GitHub account, and GitHub forbids
  approving or requesting changes on your own PR. Post every review as `COMMENT`
  and put the verdict in its body (`Verdict: CHANGES | CLEAN | BLOCKED`).
- Checkpoints: write the usual summary, screenshot list, and open doubts. Save
  them to `hw3/checkpoints/part<N>.md` (author) and post them as a PR comment
  marked `<!-- cs593-hw3:phase=<N>:head=<sha> -->`. Then record the driver
  transition and stop. The driver's human gates replace "wait for the
  student". Never cross a gate, run another stage, or launch an agent.
- The author records every review round in `hw3/agent-log.md`
  (`### [Part N] Review round k - ...`). For each finding it gives the reviewer's
  claim, the disposition, and whether the reviewer or the author was right. The
  report's reflection section depends on this record.

**Blinding for comparison runs.** A loop run may be a second, independent attempt
at an issue that was already solved once. `cs593-hw3-compare` later compares the
two runs. For that comparison to mean anything, the run must not see the other
attempt:
- Read only your own branch, `pr_base`, the base history, and the issue body.
  Do not check out, `git show`, diff, `git log` (including `--all`), or open any
  other `hw3/*` branch or tag, any other PR in the fork, other local checkouts of
  the repository, or files outside your worktree and scratch space. Listing ref
  names is allowed, so you can confirm your own branch.
- Phase 1 records `git ls-remote origin` and `git branch -a` in
  `hw3/evidence/00-blinding-refs.txt`. It states in the log that refs from other
  runs, if any, were not read.
- The reviewer treats any trace of another run as a **Blocking** integrity
  finding: a foreign branch name or SHA, copied evidence, or a reference to an
  earlier attempt. Author and reviewer get the same blinding rules.
- Neither agent learns the other run's results, and nothing about them goes into
  `hw3/context.md`. Only the student and `cs593-hw3-compare` know.

