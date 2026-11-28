# HW3 agent skills

Phase skills for HW3 (fix pallets/jinja issue #2069 on Jinja 3.1.6), modelled on
[SECQUOIA/agent-skills](https://github.com/SECQUOIA/agent-skills):
`gh-workflow-conventions` -> `hw3-conventions`, `gh-triage-issue` -> `hw3-reproduce`,
hypothesis/mutation guidance -> `hw3-root-cause` / `hw3-fix-validate`,
`gh-issue-to-pr` publication -> `hw3-submit-report`.

| Skill | HW3 part | Ends with |
|---|---|---|
| `hw3-conventions` | all | shared rules: no upstream fixes, 3.1.6 base, evidence log, checkpoints |
| `hw3-reproduce` | 1 | red pytest reproduction tests + component map |
| `hw3-root-cause` | 2 | logged hypotheses (incl. refuted) + root-cause write-up |
| `hw3-fix-validate` | 3 | patch + validation gate (matrix, runtime oracle, non-vacuity, full suite) |
| `hw3-submit-report` | 4 | HW3.md, public fork (with approval), report PDF draft + screenshot checklist |

Each phase stops at a human checkpoint with `📸 Screenshot now:` suggestions, so you can
capture evidence for the reflection report and steer the agent before it continues.
All process notes accumulate in `<clone>/hw3/agent-log.md`.

Install (symlinks): `./install.sh`. Uninstall: `./install.sh --uninstall`.
Usage: start a fresh session, then `/hw3-reproduce`, `/hw3-root-cause`, `/hw3-fix-validate`, `/hw3-submit-report`.
