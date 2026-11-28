---
name: cs593-hw3-root-cause
description: HW3 Part 2 - localize the issue 2069 defect in Jinja 3.1.6 and explain why find_undeclared_variables misclassifies branch-assigned names, using hypothesis-driven, execution-backed diagnosis and an honest log of wrong turns. Produces a diagnosis, not a patch.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-triage-issue, scientific-reviewer-explainer) for HW3
---

# HW3 Part 2: Localize and Explain the Root Cause

Read [HW3 conventions](../cs593-hw3-conventions/SKILL.md). Require the Part 1 red tests on the branch; if they are missing or green on the base, stop and route back to `cs593-hw3-reproduce`. The deliverable is an explanation of **why** the wrong name escapes, grounded in code and execution, not merely which line prints it. Do not leave source edits behind; diagnostics live in `hw3/diag/`.

## Method: hypothesis loop

Repeat until one hypothesis survives a test designed to break it:

1. **State** a falsifiable hypothesis in the log (`H1`, `H2`, ...): the mechanism and a prediction ("if X, then template T yields Y").
2. **Probe** with the cheapest decisive execution: a diag script, a `breakpoint()`-free trace via temporary prints in a *disposable copy* or monkeypatching from the diag script, or a focused pytest. Prefer instrumentation from outside the source tree (wrap/patch functions in the diag script) so `src/` stays pristine.
3. **Record** the observation, then mark the hypothesis `CONFIRMED` or `REFUTED`. A refuted hypothesis is valuable report material - keep it.

Do not accept a hypothesis because the code "looks like" it does something; require an observed intermediate state that the hypothesis predicted.

## Where to look (follow the call graph, do not guess)

- Trace `find_undeclared_variables` end to end on the reporter's template. Observe intermediate state: which names are recorded as loaded/stored/declared per scope or frame, and in what order they are visited. Dump those structures for both a correct template (passes on 3.1.6) and the failing one; the diff between those dumps usually points at the defect.
- Compare branch handling: how is an `if` with `elif`/`else` represented in the AST, and is each branch analyzed with the same rules? Check `else_` vs `elif_` handling explicitly.
- Use history within limits: `git log -L` / `git blame` on the relevant functions up to 3.1.6, and `git show` of the #1665 change. Ask what invariant that change established for #1253 and which case it did not account for. Run the #1253 scenario too - the fix must not reopen it.
- Check whether the same analysis feeds code generation. If yes, determine whether rendering is also affected (render the reporter's template with and without `output` in the context) or whether only `meta` reports wrongly. This determines the blast radius of any fix.

Avoid drifting into lexer, loaders, sandbox, async, or filters unless an observation points there; if the agent wanders, log it as an irrelevant-code detour.

## Write the diagnosis

Add a `## Root cause` section to `hw3/agent-log.md` containing:

- The exact file(s), function(s), and line ranges at 3.1.6 (`src/jinja2/<file>.py:<start>-<end>`).
- The mechanism in 3-6 sentences: what the analysis computes for each branch, how branch results are merged, and why that merge lets an all-branch assignment be reported as a context lookup.
- The relationship to #1253/#1665: what that change fixed and how it introduced this regression.
- The general class of affected templates (beyond the reporter's example): predict at least three other shapes that fail and two that must still report the name, and verify each prediction by running it. Save as `20-rootcause-predictions.txt`.
- What a correct fix must preserve (the #1253 behavior, partial-branch reporting, rendering semantics).

## Checkpoint

Checkpoint per conventions. Screenshots to suggest: the hypothesis list with refuted entries, the intermediate-state dump contrasting good vs. bad templates, and the blame/`git show` of #1665. Explicitly ask the student whether they accept the diagnosis or want to steer before `cs593-hw3-fix-validate`.
