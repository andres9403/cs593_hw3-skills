---
name: cs593-hw3-reproduce
description: HW3 Part 1 - set up Jinja 3.1.6, map the components relevant to meta.find_undeclared_variables, analyze issue 2069, and land red pytest reproduction tests with captured failure evidence. Does not diagnose the root cause or edit library source.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-triage-issue) for HW3
---

# HW3 Part 1: Explore and Reproduce

Read [HW3 conventions](../cs593-hw3-conventions/SKILL.md) first; its integrity limits and log protocol are binding. This phase must end with tests that **fail on unmodified 3.1.6 for the reported reason**, integrated into Jinja's pytest suite, plus logged evidence. Do not modify anything under `src/`.

## 1. Set up a faithful base

The student has already cloned Jinja; **do not clone**. Use the existing clone (the path the student gives, else the current directory if it is a Jinja checkout, else `~/jinja`). If none is found, stop and ask.

1. Preflight the existing clone and log the results:
   - `git remote -v`: expect the student's fork as `origin` and `pallets/jinja` as `upstream` (add `upstream` only if missing).
   - `git status --porcelain`: if the tree is dirty, stop and ask; never stash, reset, or discard the student's work.
   - Ensure the base tag exists locally: `git rev-parse -q --verify 3.1.6^{commit} || git fetch upstream tag 3.1.6 --no-tags`.
   - If `hw3/issue-2069` already exists, inspect it (`git log --oneline 3.1.6..hw3/issue-2069`) and reuse it rather than recreating; otherwise `git switch -c hw3/issue-2069 3.1.6`.
   - Confirm `HEAD` descends from 3.1.6 and record `git rev-parse 3.1.6^{commit}` - the report must identify the untouched base commit.
   - The fork's `main` is newer than 3.1.6 and may contain later changes: never read source from `main` (integrity limit 2); work only on the branch.
2. Create the project environment per the conventions, install `requirements/tests.txt` and the package in editable mode, and verify import identity and `jinja2.__version__ == "3.1.6"`.
3. Add `.venv/` to `.git/info/exclude` (not `.gitignore`) so the base tracked files stay untouched.
4. Run the existing suite once (`python -m pytest -q`) and save it as `hw3/evidence/01-setup-baseline-suite.txt`. Note pre-existing failures/skips; they are the regression baseline for Part 3.

## 2. Understand the repository (proportionally)

Build a short component map, not a tour of everything. Start at the public entry point and follow real calls:

- `Environment.parse` -> lexer/parser -> `nodes` AST (what node types an `if/elif/else` with `set` produces; inspect with `print(env.parse(src))`).
- `jinja2/meta.py` -> `find_undeclared_variables` and whatever it delegates to; follow imports and calls, and note any machinery it shares with the compiler (`compiler.py`), because a later fix there affects rendering too.
- Existing tests that pin this behavior (`tests/test_api.py::TestMeta`, `tests/test_idtracking.py`, related `test_core_tags.py` cases).

Log which files the agent opened and why, including dead ends. Write the map (5-15 lines: file -> role -> relevance) into the log; it feeds report section 1.

## 3. Understand the issue

Read the issue **body** (`gh issue view 2069 -R pallets/jinja`). If reading comments, skim for symptoms only and do not read proposed diffs (integrity limit 2). Record:

- Observed vs. expected output for the reporter's template, stated once.
- Conditions: which constructs trigger it (all-branch assignment in `if/elif/else`), which versions (3.1.4 ok, 3.1.5+ wrong), suspected change (#1665).
- Open questions about expected semantics. The documented contract is "variables that will be looked up from the context at runtime"; a name set in only *some* branches **is** still looked up when the other path runs. Write down expectations before running anything.

## 4. Reproduce

1. First run the reporter's snippet as a one-off script in `hw3/diag/` and capture its output.
2. Then write pytest tests. Default location `tests/test_issue_2069.py` (a dedicated file keeps the diff obvious; adding a `TestMeta` method in `tests/test_api.py` is also acceptable - pick one and log why). Follow existing style: an `env` fixture from `tests/conftest.py` where useful, `meta.find_undeclared_variables(env.parse(src))`, plain `assert result == {...}`.
3. Minimum reproduction set (each a separate test, exact-set assertions, not `in`/`not in` alone):
   - the reporter's `if/elif/else` template, expecting `{"control"}`;
   - a plain `if/else` with the name set in both branches;
   - at least one variant distinguishing the claimed defect from neighbours (e.g. name set before the `if` and reassigned in branches) chosen after looking at the AST.
   Tests that already pass on 3.1.6 are useful controls but do not count as reproductions - label them as controls.
4. Run only the new tests: `python -m pytest tests/test_issue_2069.py -v 2>&1 | tee hw3/evidence/02-repro-red-on-3.1.6.txt`. Confirm each red test fails at the **assertion**, with `output` (or the relevant name) as the extra element, not from an import/collection error.
5. Optional oracle: in a scratch venv outside the clone, run the same snippet against `jinja2==3.1.4` and capture it (`03-repro-oracle-3.1.4.txt`). Note the limitation from the conventions.

## 5. Commit and checkpoint

Commit the tests and `hw3/` evidence as one commit: `Add failing reproduction tests for #2069` (tests are expected red; say so in the body). Do not push.

Checkpoint per conventions. Screenshots to suggest: the reporter snippet's wrong output; the red pytest run; the component map. Then recommend `cs593-hw3-root-cause`.
