---
name: cs593-hw3-conventions
description: Shared rules for the HW3 Jinja bug-fixing assignment (pallets/jinja issue 2069 on Jinja 3.1.6) - integrity limits, workspace layout, evidence log, and human checkpoints. Read with any cs593-hw3-* phase skill; it does not authorize an action by itself.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-workflow-conventions) for HW3
---

# HW3 Conventions

Shared policy for `cs593-hw3-reproduce`, `cs593-hw3-root-cause`, `cs593-hw3-fix-validate`, and `cs593-hw3-submit-report`. The assignment grades the **process** as much as the patch: the student must later show, with screenshots, how the agent explored, guessed, erred, and corrected itself. Every rule below serves either academic integrity or that evidence trail.

## Fixed facts

- Upstream: `https://github.com/pallets/jinja`, tag `3.1.6` (annotated tag; dereference with `git rev-parse 3.1.6^{commit}`).
- Bug: issue `#2069` - `jinja2.meta.find_undeclared_variables()` reports a name as undeclared although it is assigned in every branch of an `if/elif/else`. Reporter says 3.1.4 was correct and 3.1.5 regressed, suspecting the fix for `#1253` (PR `#1665`).
- Test framework: `pytest`, tests under `tests/`, existing meta tests in `tests/test_api.py::TestMeta`, symbol-tracking tests in `tests/test_idtracking.py`. Pinned test deps: `requirements/tests.txt`. Changelog: `CHANGES.rst`.

## Integrity limits (never relax these)

1. Start from 3.1.6. Never install, vendor, or diff against a Jinja release or branch newer than 3.1.6, and never "fix" by upgrading.
2. Do not look at upstream fixes. Do not open later versions of source files on `main`, PRs or commits that reference `#2069`, forks' patches, or patches pasted in issue comments, blog posts, or Q&A sites. If such content is encountered by accident, stop reading, record it in the log, and tell the student.
3. Allowed history: the issue body, git history **up to and including 3.1.6** (`git log`, `git blame`, `git show`), and the pre-3.1.6 change that introduced the regression (#1253 / #1665). Understanding what a change did is investigation; copying a later fix is not.
4. Allowed oracle: an *old* release (3.1.4) in a separate throwaway venv may be used to compare behavior, never as code to copy. Remember 3.1.4 had its own bug (#1253), so it is not ground truth.
5. Never fabricate evidence: no invented outputs, no staged "mistakes", no claim that a test ran when it did not. If the agent was wrong, the log says so plainly; if it was right the first time, the log says that too.

## Workspace layout

```
<clone>/                       # student's existing fork clone (default ~/jinja), branch hw3/issue-2069 from 3.1.6
  .venv/                       # project env (gitignored)
  hw3/
    agent-log.md               # chronological process journal (committed)
    evidence/                  # captured command outputs (committed)
      NN-<phase>-<what>.txt
    diag/                      # throwaway diagnostic scripts (committed only if cited in the report)
  tests/test_issue_2069.py     # reproduction + validation tests (or the location chosen in cs593-hw3-reproduce)
```

The clone already exists (default `~/jinja`, a fork of pallets/jinja with `origin` = student's fork, `upstream` = pallets/jinja); phase skills never clone it again. Its `main` branch is newer than 3.1.6 - never read source from it. Keep the scratch oracle venv (3.1.4) **outside** the clone.

## Evidence log protocol

Append to `hw3/agent-log.md` at every meaningful step, newest last, using this entry shape:

```markdown
### [Part N] <short title> - <YYYY-MM-DD HH:MM>
- **Action:** what was run/read (exact command or file:line).
- **Observation:** the decisive output, quoted briefly; full output in hw3/evidence/<file>.
- **Hypothesis / decision:** current belief and why; mark `REFUTED` / `CONFIRMED` when later tested.
- **Agent misstep?** yes/no - if yes, what was wrong and what corrected it (execution feedback, student hint, re-reading code).
- **Screenshot:** suggested capture for the report (or "none").
```

Capture full command output with `... 2>&1 | tee hw3/evidence/NN-<phase>-<what>.txt`, and always record the git SHA (`git rev-parse --short HEAD`) and whether the tree was dirty. Prefixes: `01-` through `19-` Part 1, `20-` Part 2, `30-` Part 3, `40-` Part 4.

Record student interventions verbatim (quote the prompt), because the report must say how much human guidance was needed.

## Human checkpoints

Each phase skill ends at a checkpoint. At a checkpoint:

1. Summarize in at most ten lines what was established, with evidence file paths.
2. List `📸 Screenshot now:` items - the terminal views the student should capture before continuing.
3. List open doubts honestly (what is unverified, what might be wrong).
4. Stop. Do not start the next phase until the student says so. Never declare the bug "fixed" before `cs593-hw3-fix-validate` has passed its full gate.

## Execution conventions

- Use the clone's `.venv` (`uv venv` + `uv pip install -r requirements/tests.txt -e .`, or `python -m venv` + `pip`). Verify `python -c "import jinja2, sys; print(jinja2.__file__, jinja2.__version__)"` resolves to `<clone>/src/jinja2` before trusting any result.
- Run tests with `python -m pytest` from the clone root, matching `tox.ini` (`pytest -v --tb=short`).
- Keep edits inside the clone. Do not touch the student's other checkouts. Commit or push only when the active phase skill says so; pushing to GitHub is outward-facing and needs the student's explicit go-ahead.
- Follow Jinja's style: type hints, double quotes, black/flake8 via `.pre-commit-config.yaml`, small focused diffs, a `CHANGES.rst` entry for a user-visible fix.
