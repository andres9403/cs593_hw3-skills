# CS593 HW3 — Coding-Agent Skills for Fixing Jinja Issue #2069

Agent skills used to drive a coding agent (Claude Code or Codex) through **CS593 Homework 3: Bug Fixing with Coding Agents**: reproduce, root-cause, fix, and validate
[pallets/jinja#2069](https://github.com/pallets/jinja/issues/2069) —
`meta.find_undeclared_variables()` reports a variable as undeclared even when it is assigned in **every** branch of an `if/elif/else` — starting from **Jinja 3.1.6**.

The skills encode *how* the agent must work (process, integrity limits, evidence, checkpoints), **not** the answer: they contain no root cause and no patch, so the agent's investigation can be observed and evaluated honestly in the reflection report.

They are adapted from [SECQUOIA/agent-skills](https://github.com/SECQUOIA/agent-skills) (MIT).

## Skills

| Skill | HW3 part | Adapted from | Output |
|---|---|---|---|
| [`cs593-hw3-conventions`](skills/cs593-hw3-conventions/SKILL.md) | all | `gh-workflow-conventions` | Shared rules: 3.1.6 base, no upstream fixes, evidence-log format, human checkpoints |
| [`cs593-hw3-reproduce`](skills/cs593-hw3-reproduce/SKILL.md) | 1 — exploration & reproduction | `gh-triage-issue` | Jinja 3.1.6 setup, component map, **red** pytest reproduction tests |
| [`cs593-hw3-root-cause`](skills/cs593-hw3-root-cause/SKILL.md) | 2 — localization & root cause | `gh-triage-issue`, `scientific-reviewer-explainer` | Hypothesis log (incl. refuted ones), execution-backed root-cause write-up |
| [`cs593-hw3-fix-validate`](skills/cs593-hw3-fix-validate/SKILL.md) | 3 — fix & validation | `gh-issue-to-pr`, mutation-testing guidance | Minimal patch + validation gate (see below) |
| [`cs593-hw3-submit-report`](skills/cs593-hw3-submit-report/SKILL.md) | 4 — submission & reflection | `gh-issue-to-pr` publication | `HW3.md`, public fork preserving 3.1.6, report PDF draft + screenshot checklist |

Each `skills/<name>/` folder holds a `SKILL.md` (Claude Code / Codex) and an `agents/openai.yaml` sidecar (Codex display metadata).

## Installation

Requirements: Bash, Git, Python ≥ 3.8, [`gh`](https://cli.github.com/) (authenticated) and optionally [`uv`](https://docs.astral.sh/uv/); `pandoc` + `xelatex` for the report PDF.

```bash
git clone https://github.com/andres9403/cs593_hw3-skills.git ~/cs593_hw3-skills
cd ~/cs593_hw3-skills
./install.sh              # symlinks skills into ~/.claude/skills and ~/.codex/skills (if present)
./install.sh --uninstall  # removes those symlinks
```

Start a **new** agent session afterwards so the skills are discovered.

## Usage — the workflow

Run the phases in order. Every phase **stops at a human checkpoint**: it summarizes what was established (with evidence paths), lists `📸 Screenshot now:` items, states open doubts, and waits for you before continuing.

```
/cs593-hw3-reproduce ─▶ ✋ ─▶ /cs593-hw3-root-cause ─▶ ✋ ─▶ /cs593-hw3-fix-validate ─▶ ✋ ─▶ /cs593-hw3-submit-report ─▶ ✋
```

1. **`/cs593-hw3-reproduce`** — uses your **existing** Jinja fork clone (default `~/jinja`, or a path you give; no re-cloning), fetches tag `3.1.6` from `upstream` if missing, creates branch `hw3/issue-2069` from tag `3.1.6`, sets up `.venv`, records a baseline full-suite run, maps the relevant components starting from `jinja2/meta.py`, and adds `tests/test_issue_2069.py`, which must **fail on unmodified 3.1.6** at the assertion.
2. **`/cs593-hw3-root-cause`** — falsifiable hypotheses `H1, H2, …`, each tested by execution (intermediate-state dumps of a good vs. bad template, `git blame`/`git show` of the pre-3.1.6 change #1665) and marked `CONFIRMED`/`REFUTED`; ends with a *Root cause* section (file:lines, mechanism, affected template class).
3. **`/cs593-hw3-fix-validate`** — plans and applies a minimal patch (+ `CHANGES.rst`), then must pass a validation gate:
   - reproduction tests now green (unchanged);
   - expected-behavior matrix: all branches / some branches / `if-elif` without `else` / nested `if`s / block `set` / tuple unpacking / loop & macro scopes / the #1253 scenario;
   - **runtime oracle**: each expectation is checked by actually rendering the template with and without the variable in the context;
   - **non-vacuity**: with the fix reverted in a disposable copy, the new tests go red;
   - full regression suite vs. baseline, style/type checks, rendering parity.

   Failed attempts are logged, not hidden; after three it stops and asks you.
4. **`/cs593-hw3-submit-report`** — writes `HW3.md` (setup, reproduce-the-failure, run-the-tests), verifies it from a fresh clone, **asks your approval** before pushing the branch to your fork (`origin`) and making it the default branch, then drafts `hw3/report/report.pdf` from the evidence log with screenshot slots and `TODO(student)` markers for your own judgments.

Example invocations:

```text
/cs593-hw3-reproduce   repo at ~/jinja
/cs593-hw3-root-cause
/cs593-hw3-fix-validate
/cs593-hw3-submit-report
```

## Evidence produced in the Jinja clone

```
~/jinja/
  hw3/agent-log.md     # chronological journal: action, observation, hypothesis, agent missteps, screenshot hints, your prompts
  hw3/evidence/        # tee'd outputs: 01-* setup/repro, 20-* root cause, 30-* fix/validation, 40-* submission
  hw3/diag/            # diagnostic scripts
  tests/test_issue_2069.py
```

The reflection report is written only from these files, so every claim is traceable.

## Integrity rules enforced by the skills

- Start from Jinja **3.1.6**; never upgrade or diff against newer releases or `main`.
- Never read or copy upstream fixes (later commits, PRs or comment patches for #2069). Accidental exposure is logged and reported.
- History up to 3.1.6 (including the #1253/#1665 change that caused the regression) may be inspected; Jinja 3.1.4 may be used only as a behavioral comparison in a separate venv.
- No fabricated outputs, staged mistakes, or premature "fixed" claims.
- Pushing to GitHub always needs your explicit approval; no PR is opened against `pallets/jinja`.

## License

MIT — see [LICENSE](LICENSE). Derived in structure and wording from SECQUOIA/agent-skills (MIT, © David E. Bernal Neira and SECQUOIA contributors).
