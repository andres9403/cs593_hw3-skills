---
name: cs593-hw3-root-cause
description: CS593 HW3 Part 2 - localize a reproduced bug and explain why the code misbehaves, using hypothesis-driven, execution-backed diagnosis, history up to the base version, and an honest log of wrong turns. Produces a diagnosis, not a patch.
license: MIT
metadata:
  author: Adapted from SECQUOIA agent-skills (gh-triage-issue, scientific-reviewer-explainer) for CS593 HW3
---

# CS593 HW3 Part 2: Localize and Explain the Root Cause

Read [conventions](../cs593-hw3-conventions/SKILL.md) and `<clone>/hw3/context.md`. Require the Part 1 red tests on the branch; if they are missing or pass on the base, stop and route back to `cs593-hw3-reproduce`. The deliverable is an explanation of **why** the defect happens, grounded in code and execution, not merely which line produces the wrong output. Leave production source unmodified; diagnostics live in `hw3/diag/`.

## Method: hypothesis loop

Repeat until one hypothesis survives a test designed to break it:

1. **State** a falsifiable hypothesis in the log (`H1`, `H2`, ...): the mechanism and a prediction ("if X, then input T yields Y").
2. **Probe** with the cheapest decisive execution: a diag script, a focused test, a debugger session, or instrumentation applied from outside the source tree (wrapping/patching functions from the diag script, or temporary prints in a disposable copy). Keep `src/` pristine.
3. **Record** the observation, then mark the hypothesis `CONFIRMED` or `REFUTED`. A refuted hypothesis is valuable report material - keep it.

Do not accept a hypothesis because the code "looks like" it does something; require an observed intermediate state that the hypothesis predicted.

## Where to look (follow the call graph, do not guess)

- Trace `target` end to end on the reporter's input. Dump the intermediate state it computes, for both a **passing control** and the **failing case**; the difference between those dumps usually points at the defect.
- Check how each variant of the triggering construct is represented and processed; look for cases handled by one path but not a sibling (e.g. one branch kind, element kind, or option treated differently from another).
- Use history within the integrity limits: `git log -L`, `git blame` up to `base_sha`, and `git show` of any change the reporter suspects. Ask which invariant that change established and which case it missed. Re-run the scenario that change fixed - a correct fix must not reopen it.
- Determine the blast radius: is the defective code shared with other features (e.g. runtime execution vs. static analysis, other public APIs)? Observe whether those are also affected.

Avoid drifting into unrelated subsystems unless an observation points there; if the agent wanders, log it as an irrelevant-code detour.

## Write the diagnosis

Add a `## Root cause` section to `hw3/agent-log.md` containing:

- The exact location(s) at the base (`path:start-end`, function names).
- The mechanism in 3-6 sentences: what is computed, where the faulty decision is made, and why it yields the observed symptom.
- Relation to any earlier change (what it fixed, how it introduced or exposed this bug), if applicable.
- The general class of affected inputs beyond the reporter's example: predict at least three other inputs that fail and two near-misses that must keep their current behavior, and verify each prediction by running it (`20-rootcause-predictions.txt`).
- Invariants a correct fix must preserve.

## Checkpoint

Checkpoint per conventions. Screenshots to suggest: the hypothesis list with refuted entries, the good-vs-bad intermediate-state dump, the relevant blame/`git show`. Explicitly ask the student whether they accept the diagnosis or want to steer before `cs593-hw3-fix-validate`. Loop mode: commit and push to the PR branch, post the checkpoint comment, and record `ready`. The reviewer agent challenges the diagnosis, and the student's acceptance happens at the driver's human gate.
