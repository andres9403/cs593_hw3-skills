# CS593 HW3 — Coding-Agent Skills for Fixing a Bug in an Unfamiliar Codebase

Agent skills that drive a coding agent (Claude Code or Codex) through **CS593 Homework 3: Bug Fixing with Coding Agents** for **any GitHub issue in any already-cloned repository**, starting from a mandated base version: understand the repo, reproduce the bug with failing tests, find the root cause, implement and validate a general fix, and package the submission and reflection report.

The skills encode *how* the agent must work (process, integrity limits, evidence, checkpoints), **not** the answer: they contain no project-specific root cause or patch, so the agent's investigation can be observed and evaluated honestly in the reflection report.

They are adapted from [SECQUOIA/agent-skills](https://github.com/SECQUOIA/agent-skills) (MIT).

## Skills

| Skill | HW3 part | Adapted from | Output |
|---|---|---|---|
| [`cs593-hw3-conventions`](skills/cs593-hw3-conventions/SKILL.md) | all | `gh-workflow-conventions` | Shared rules: task context file, base-version and no-upstream-fix limits, evidence-log format, human checkpoints |
| [`cs593-hw3-reproduce`](skills/cs593-hw3-reproduce/SKILL.md) | 1 — exploration & reproduction | `gh-triage-issue` | Base-version setup, component map, **red** reproduction tests in the project's own test framework |
| [`cs593-hw3-root-cause`](skills/cs593-hw3-root-cause/SKILL.md) | 2 — localization & root cause | `gh-triage-issue`, `scientific-reviewer-explainer` | Hypothesis log (incl. refuted ones), execution-backed root-cause write-up |
| [`cs593-hw3-fix-validate`](skills/cs593-hw3-fix-validate/SKILL.md) | 3 — fix & validation | `gh-issue-to-pr`, mutation-testing guidance | Minimal patch + validation gate (see below) |
| [`cs593-hw3-submit-report`](skills/cs593-hw3-submit-report/SKILL.md) | 4 — submission & reflection | `gh-issue-to-pr` publication | `HW3.md`, public fork preserving the base commit, report PDF draft + screenshot checklist |
| [`cs593-hw3-review-pr`](skills/cs593-hw3-review-pr/SKILL.md) | loop mode — reviewer | `gh-review-pr` | Adversarial review of the current phase on the PR: re-runs claims on the exact head, tries to break them, posts one `COMMENT` verdict |
| [`cs593-hw3-address-review`](skills/cs593-hw3-address-review/SKILL.md) | loop mode — author | `gh-address-review-comments` | Verified dispositions, append-only fixes within the phase scope, "who was right" log entries, PR replies |
| [`cs593-hw3-compare`](skills/cs593-hw3-compare/SKILL.md) | comparison | — | Single-agent run vs adversarial loop on the same issue: cross-tests both fixes against both test sets, blinding audit, [pre-registered rubric](skills/cs593-hw3-compare/references/rubric.md), report section 5 |
| [`cs593-hw3-verify-review`](skills/cs593-hw3-verify-review/SKILL.md) | loop mode — reviewer | `gh-verify-review-resolution` | Per-finding status on the new head, phase invariants re-checked, whether another round is justified |

Each `skills/<name>/` folder holds a `SKILL.md` (Claude Code / Codex) and an `agents/openai.yaml` sidecar (Codex display metadata).

## Installation

Requirements: Bash, Git, [`gh`](https://cli.github.com/) (authenticated), the target project's own toolchain (e.g. Python + `uv`/`venv`, Node, ...), and `pandoc` + `xelatex` for the report PDF.

```bash
git clone https://github.com/andres9403/cs593_hw3-skills.git ~/cs593_hw3-skills
cd ~/cs593_hw3-skills
./install.sh              # symlinks skills into ~/.claude/skills and ~/.codex/skills (if present)
./install.sh --uninstall  # removes those symlinks
```

Start a **new** agent session afterwards so the skills are discovered.

## Usage — the workflow

Prerequisite: a local clone of the target repository (ideally your fork, with the original as `upstream`).

Give the inputs once to the first phase; it writes them to `<clone>/hw3/context.md` (issue, upstream, base ref + SHA, branch, test command, test file, target behavior) and the later phases read that file. Every phase **stops at a human checkpoint**: a summary with evidence paths, `📸 Screenshot now:` items, open doubts — then it waits for you.

```
/cs593-hw3-reproduce ─▶ ✋ ─▶ /cs593-hw3-root-cause ─▶ ✋ ─▶ /cs593-hw3-fix-validate ─▶ ✋ ─▶ /cs593-hw3-submit-report ─▶ ✋
```

1. **`/cs593-hw3-reproduce <issue> base <tag/commit> [repo at <path>]`** — uses the existing clone (no re-cloning), fetches the base from `upstream` if missing, creates `hw3/issue-<N>` from it, discovers the test command from the project's docs/CI, records a baseline full-suite run, maps the components relevant to the issue, and adds a `test_issue_<N>` test file that must **fail on the unmodified base** at the assertion.
2. **`/cs593-hw3-root-cause`** — falsifiable hypotheses `H1, H2, …`, each tested by execution (intermediate-state dumps of a passing control vs. the failing case, `git blame`/`git show` up to the base) and marked `CONFIRMED`/`REFUTED`; ends with a *Root cause* section (location, mechanism, affected input class, invariants to preserve).
3. **`/cs593-hw3-fix-validate`** — plans and applies a minimal patch (+ changelog entry if the project keeps one), then must pass a validation gate:
   - reproduction tests now pass, unchanged;
   - expected-behavior matrix: positive cases, near-misses that must keep their behavior, composition/nesting, construct variants, previously fixed scenarios;
   - **independent oracle**: each expectation is checked through another path (e.g. actually executing the input), not by trusting the code under test;
   - **non-vacuity**: with only the fix reverted in a disposable copy, the new tests fail again;
   - full regression suite vs. baseline, linters/type checks, parity of features sharing the patched code.

   Failed attempts are logged, not hidden; after three it stops and asks you.
4. **`/cs593-hw3-submit-report`** — writes `HW3.md` (setup, reproduce-the-failure, run-the-tests), verifies it from a fresh clone, **asks your approval** before pushing the branch to your fork and making it the default branch, then drafts `hw3/report/report.pdf` from the evidence log with screenshot slots and `TODO(student)` markers for your own judgments.

Example (the assignment's issue):

```text
/cs593-hw3-reproduce https://github.com/pallets/jinja/issues/2069 base 3.1.6 repo at ~/jinja
/cs593-hw3-root-cause
/cs593-hw3-fix-validate
/cs593-hw3-submit-report
```

Anything else you type after a command is passed to the agent as extra instructions for that phase (e.g. "explain why you open each file") — useful evidence of your guidance for the report.

## Loop mode — adversarial author/reviewer PR loop

The phases can also run as the SECQUOIA-style adversarial loop on **one draft PR
in your fork**. Codex is the author: it runs each phase skill and addresses
findings. Claude is the reviewer: it attacks each phase and verifies the fixes.
The loop is driven by the `cs593-hw3` profile of SECQUOIA's `gh-pr-pipeline`.

```
for phase in reproduce, root-cause, fix-validate:
  Codex  $cs593-hw3-<phase>          (phase 1 opens the draft PR; later phases push to it)
  Claude /cs593-hw3-review-pr        (COMMENT review: Verdict CHANGES | CLEAN | BLOCKED)
  ✋ human gate 1: continue | repeat | stop
  Codex  $cs593-hw3-address-review   (only if there were findings)
  Claude /cs593-hw3-verify-review    (another round? capped at 3)
  ✋ human gate 2: approve → next phase | changes | reject
then /cs593-hw3-submit-report by hand
```

One-time setup, with `base_sha` = the mandated base commit:

```bash
cd ~/proj                                           # clone whose origin is your fork
git push origin <base_sha>:refs/heads/hw3/base-<base_ref>
gh-pr-pipeline start https://github.com/<upstream>/issues/<N> \
  --profile cs593-hw3 --pr-repo <you>/<proj> --base hw3/base-<base_ref>
# create the project env inside the printed managed worktree
# (Codex's network is limited to GitHub)
gh-pr-pipeline run https://github.com/<upstream>/issues/<N>
gh-pr-pipeline respond <PR-url> continue|approve ...   # at each human gate
```

**Comparing both approaches.** For the homework discussion, the same issue can be solved
twice. First with the manual phase skills (single agent), then with the loop, kept
blind to the first run. `--author claude` keeps the author model the same as the
single-agent run, so the comparison isolates the process. Without it, Codex is the
author and model and process differ together.

```bash
gh repo edit <you>/<proj> --default-branch main   # hide the run-1 branch while run 2 works
gh-pr-pipeline start https://github.com/<upstream>/issues/<N> --profile cs593-hw3 \
  --pr-repo <you>/<proj> --base hw3/base-<base_ref> --author claude
# ... run 2 to ready_to_merge, then on the run-1 branch:
/cs593-hw3-compare      # fills the pre-registered rubric; asks before pushing
                        # and before restoring the default branch
```

The loop never touches `upstream`: no PR, comments, or cross-reference links.
It never merges, force-pushes, or resolves threads. Both agents push with your
GitHub account, so reviews are posted as `COMMENT` with the verdict in the body.
Each round is logged in `hw3/agent-log.md` with "who was right", which feeds the
reflection report. See the **Loop mode** section of
[`cs593-hw3-conventions`](skills/cs593-hw3-conventions/SKILL.md).

## Evidence produced in the clone

```
<clone>/
  hw3/context.md       # task parameters shared by all phases
  hw3/agent-log.md     # chronological journal: action, observation, hypothesis, agent missteps, screenshot hints, your prompts
  hw3/evidence/        # tee'd outputs: 01-* setup/repro, 20-* root cause, 30-* fix/validation, 40-* submission
  hw3/diag/            # diagnostic scripts
  hw3/checkpoints/     # each phase's checkpoint report, saved verbatim
  <tests>/test_issue_<N>.*
```

The reflection report is written only from these files, so every claim is traceable.

## Integrity rules enforced by the skills

- Start from the mandated base version; never upgrade or take behavior from newer releases or the default branch.
- Never read or copy upstream fixes (later commits, PRs or comment patches for the issue). Accidental exposure is logged and reported.
- History up to the base (including a change suspected of causing a regression) may be inspected; an older release may be used only as a behavioral comparison in a separate environment.
- No fabricated outputs, staged mistakes, or premature "fixed" claims.
- Pushing always needs your explicit approval; no PR is opened against the upstream project.

## License

MIT — see [LICENSE](LICENSE). Derived in structure and wording from SECQUOIA/agent-skills (MIT, © David E. Bernal Neira and SECQUOIA contributors).
