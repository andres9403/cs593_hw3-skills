# CS593 HW3 agent skills

Phase skills for HW3 (fix pallets/jinja issue #2069 on Jinja 3.1.6), modelled on
[SECQUOIA/agent-skills](https://github.com/SECQUOIA/agent-skills):
`gh-workflow-conventions` -> `cs593-hw3-conventions`, `gh-triage-issue` -> `cs593-hw3-reproduce`,
hypothesis/mutation guidance -> `cs593-hw3-root-cause` / `cs593-hw3-fix-validate`,
`gh-issue-to-pr` publication -> `cs593-hw3-submit-report`.

| Skill | HW3 part | Ends with |
|---|---|---|
| `cs593-hw3-conventions` | all | shared rules: no upstream fixes, 3.1.6 base, evidence log, checkpoints |
| `cs593-hw3-reproduce` | 1 | red pytest reproduction tests + component map |
| `cs593-hw3-root-cause` | 2 | logged hypotheses (incl. refuted) + root-cause write-up |
| `cs593-hw3-fix-validate` | 3 | patch + validation gate (matrix, runtime oracle, non-vacuity, full suite) |
| `cs593-hw3-submit-report` | 4 | HW3.md, public fork (with approval), report PDF draft + screenshot checklist |

Each phase stops at a human checkpoint with `📸 Screenshot now:` suggestions, so you can
capture evidence for the reflection report and steer the agent before it continues.
All process notes accumulate in `<clone>/hw3/agent-log.md`.

Install (symlinks): `./install.sh`. Uninstall: `./install.sh --uninstall`.
Usage: start a fresh session, then `/cs593-hw3-reproduce`, `/cs593-hw3-root-cause`, `/cs593-hw3-fix-validate`, `/cs593-hw3-submit-report`.
