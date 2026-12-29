---
name: tasks
description: Turn an approved requirements document into a dependency-ordered tasks.md and per-task implementation/progress docs with test cases, dependencies, and parallelization notes.
---

# Tasks

Use this skill after a requirements document is approved to produce an execution-ready task plan.

## Goal

Produce a `tasks.md` that breaks the approved requirements into small, reviewable, dependency-aware tasks, plus a per-task implementation markdown file for documenting the task and tracking progress.

## Inputs

- Approved `requirements.md` (default location: `~/Workspace/specs/<feature-slug>/requirements.md`)
- Relevant codebase context (to identify files, test surfaces, and dependencies)

If the requirements are missing or not approved, go back to the `requirements` skill first unless the user explicitly asks to proceed anyway.

## Output

- Feature folder: `~/Workspace/specs/<feature-slug>/`
- Output files:
  - `~/Workspace/specs/<feature-slug>/tasks.md` (task index/plan)
  - `~/Workspace/specs/<feature-slug>/tasks/T<id>-<slug>.md` (one implementation/progress file per task)

## Workflow

1. **Read and map requirements**
   - Read the approved requirements document.
   - Map every user story / acceptance criterion to one or more tasks.
   - Identify gaps that would block implementation; raise them before finalizing.

2. **Inspect the codebase**
   - Find the likely code areas, existing patterns, and test locations.
   - Note integration points and risky areas.
   - Prefer tasks that align with existing project structure.

3. **Break work into tasks**
   - Create tasks that produce a human-reviewable commit.
   - **Target size: ~400 lines changed per task** (including tests/docs as applicable).
   - **At ~800 lines, split the task** unless there is a strong reason not to.
   - Split by vertical slice, boundary, or risk when possible (not arbitrary file chunks).
   - Include tests in the same task as the behavior they verify unless there is a clear dependency reason.

4. **Define dependencies and parallelism**
   - For each task, list dependencies (other task IDs).
   - Mark whether the task can run in parallel with others once dependencies are met.
   - Prefer a plan with safe parallel lanes when work is independent.

5. **Specify test cases**
   - For each task, list concrete test cases (unit/integration/e2e/manual as appropriate).
   - Include at least the happy path and key edge/failure cases from requirements.
   - Note the command or test file area when known.

6. **Produce `tasks.md` and per-task implementation files**
   - Use the templates below.
   - Make tasks actionable: clear outcome, files/areas, tests, and done criteria.
   - Keep IDs stable (`T1`, `T2`, ...).
   - Create one implementation markdown file per task in `tasks/` (e.g. `tasks/T1-add-api-endpoint.md`).
   - Put the detailed task brief and progress log in the per-task file; keep `tasks.md` as the index/source of truth for dependencies and status.

7. **Get approval**
   - Summarize task count, critical path, parallelizable work, and the created per-task files.
   - Ask the user to approve the tasks document.
   - Do not start implementation until approved (or the user explicitly asks to proceed).

## `tasks.md` template

```md
# <Feature Name> Tasks

## Status
- Draft | Approved
- Source requirements: `./requirements.md`
- Owner: <name/user>
- Last updated: <YYYY-MM-DD>

## Planning Notes
- Target task size: ~400 lines (split at ~800 lines)
- Max parallel workers (default for implementation): 3
- Critical path: <T1 -> T3 -> ...>
- Parallel lanes: <summary>

## Requirement Coverage
- US-1 -> T1, T2
- US-2 -> T3

## Tasks

### T1: <short title>
- **Status:** todo | in_progress | blocked | done
- **Implementation doc:** `./tasks/T1-<slug>.md`
- **User stories:** US-1
- **Goal:** <what this task delivers>
- **Depends on:** none
- **Can run in parallel:** yes/no (explain briefly)
- **Estimated size:** ~<N> lines
- **Files/areas:** `path/to/area`, ...

**Work**
- [ ] <implementation step>
- [ ] <implementation step>

**Test cases**
- [ ] <test case> (`test/location_or_command`)
- [ ] <edge/failure case>

**Done when**
- [ ] Acceptance criteria for this slice are met
- [ ] Tests pass
- [ ] Change is ready for human review/commit

### T2: <short title>
- **Status:** todo
- **Implementation doc:** `./tasks/T2-<slug>.md`
- **User stories:** 
- **Goal:** 
- **Depends on:** T1
- **Can run in parallel:** no
- **Estimated size:** ~<N> lines
- **Files/areas:** 

**Work**
- [ ] 

**Test cases**
- [ ] 

**Done when**
- [ ] 

## Execution Order
1. T1
2. T2 (after T1)
3. ...

## Risks / Splits
- <tasks that may need splitting or extra care>

## Approval
- [ ] User approved tasks
```

## Per-task implementation doc template (`tasks/T<id>-<slug>.md`)

Create one file per task and keep it updated during implementation.

```md
# T<id>: <short title>

## Status
- todo | in_progress | blocked | done
- Owner/worker: <unassigned>
- Last updated: <YYYY-MM-DD>

## Context
- Feature: <feature-name>
- Requirements: `../requirements.md`
- Task plan: `../tasks.md`
- User stories: <US-x>
- Dependencies: <none | T...>
- Parallel-safe: <yes/no>

## Goal
<What this task delivers>

## Scope
**In scope**
- 

**Out of scope (for this task)**
- 

## Files / Areas
- `path/to/area`

## Implementation Plan
- [ ] <step>
- [ ] <step>

## Test Plan
- [ ] <test case> (`command or test path`)
- [ ] <edge/failure case>

## Progress Log
### <YYYY-MM-DD HH:MM>
- Status: todo/in_progress/blocked/done
- Worktree/branch: <path / branch>
- Notes: <what changed / what was found>

## Results
- Files changed:
  - 
- Tests run:
  - 
- Commits:
  - 

## Blockers / Follow-ups
- 
```

## Quality bar

- Every requirement/story is covered by at least one task.
- Dependencies are explicit and form a workable execution order.
- Parallel-safe tasks are clearly marked.
- Each task is small enough for human review (target ~400 lines, split at ~800).
- Test cases are specific, not vague.
- Each task has a per-task implementation/progress markdown file stored with the spec.
- The document is ready to feed directly into the `implement` skill.
