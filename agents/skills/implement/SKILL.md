---
name: implement
description: Execute an approved tasks.md by dispatching dependency-ready tasks to interactive OpenCode Rex tabs in separate worktrees, respecting a max worker limit, and tracking progress until completion.
---

# Implement

Use this skill after a tasks document is approved to carry out the planned work.

## Goal

Implement the tasks in `tasks.md` in dependency order, using Rex tabs as worker sessions, while keeping progress visible and respecting concurrency limits.

## Inputs

- Approved `tasks.md` (default: `~/Workspace/specs/<feature-slug>/tasks.md`)
- Approved `requirements.md` in the same spec folder (for acceptance context)
- Optional user override: max worker tabs (default: 3)

If tasks are missing or not approved, go back to the `tasks` skill first unless the user explicitly asks to proceed anyway.

## Core rules

- **Default max workers:** 3 concurrent worker tabs.
- **Override:** if the user specifies a max worker count, use it.
- **Worker launch mode:** always open workers as normal interactive `opencode` sessions (do **not** use `opencode run` or `opencode run --agent ...`). This lets the user handle permission prompts.
- **Agent selection:** after OpenCode opens and before sending the task prompt, switch to the `worker` agent. Send `/agents`, press Enter to invoke the command and open the agent picker, type `worker` (filter the list), then press Enter to select it. Use separate `rex send` calls with short pauses; do not combine typing `worker` and Enter via `--submit` in one call.
- **Prompt delivery:** after confirming the `worker` agent is selected, submit the task prompt to the worker with `rex send --submit ...`.
- **Permissions:** workers may request file/shell permissions. The user can handle prompts interactively; optionally preconfigure project `opencode.jsonc` permissions for `~/Worktrees/*` (and the spec directory if needed) to reduce prompts.
- **Dependency order only:** never start a task until all its dependencies are `done`.
- **Parallel only when safe:** only run tasks concurrently when `tasks.md` marks them parallel-safe and their dependencies are satisfied.
- **One task per worker tab:** each worker owns exactly one task at a time.
- **One worktree per worker:** each worker gets its own git worktree (and branch) for its task. Never run two workers in the same worktree/directory.
- **Worktree location:** create worktrees in `~/Worktrees` (not inside the main repo unless the user asks).
- **Track state:** keep `tasks.md` and each task's implementation doc current (`todo`, `in_progress`, `blocked`, `done`) with progress/results.

## Workflow

1. **Load the plan**
   - Read `tasks.md` and `requirements.md`.
   - Build the execution queue from task IDs, dependencies, and parallelization notes.
   - Locate each task's implementation doc (`tasks/T<id>-<slug>.md`) referenced by `tasks.md`; create it from the tasks template if missing.
   - Confirm max workers (default 3 or user-provided override).

2. **Prepare for execution**
   - Identify your current Rex session (commands default to your session). Use `$REX_BLOCK` when selecting your pane if needed.
   - Determine the main project repo/directory for the feature.
   - Confirm the base branch/commit for worktrees:
     - For tasks with no dependencies, base on the agreed main/base branch.
     - For dependent tasks, base on the branch/commit that contains the completed dependency work (or merge/integrate dependency results first), unless the plan specifies otherwise.
   - Create a dedicated worktree for each worker in `~/Worktrees` before launching it. Name it clearly (e.g. by repo + feature + task ID). Record the worktree path and branch.
   - Optional (to reduce prompts): ensure project permissions allow worker edits in `~/Worktrees/*` and the spec folder (e.g. `~/Workspace/specs/*`) if needed. Do not use non-interactive auto-run modes just to avoid prompts.

   Example worktree creation (adjust to project conventions):

   ```sh
   git worktree add -b <feature>/<task-id> ~/Worktrees/<repo>-<feature>-<task-id> <base-ref>
   ```

3. **Select ready tasks**
   - A task is ready when status is `todo` and all dependencies are `done`.
   - Respect max workers: `running_workers < max_workers`.
   - Prefer critical-path tasks first when multiple tasks are ready.

4. **Start each task in a new Rex tab**
   - Create the task's worktree (if not already created for this dispatch).
   - Update the task's implementation doc (`tasks/T<id>-<slug>.md`) to `in_progress` with worktree/branch and start time/notes.
   - For each task to start, create a new tab in the current Rex session with `rex window new ... --json` and launch a normal interactive `opencode` in the task worktree.
   - Capture the tab's block ID from the `rex window new` JSON result.
   - Switch the session to the `worker` agent before sending the prompt: send `/agents`, press Enter to open the agent picker, type `worker` to filter, then press Enter to select. Confirm via `rex capture` that the footer shows `Worker` before sending the prompt.
   - After `worker` is selected, send the task prompt with `rex send --submit -b <block-id> "<task prompt>"`.
   - The task prompt should include:
     - feature slug and spec paths (`requirements.md`, `tasks.md`, and the task's implementation doc)
     - the assigned task ID and full task section
     - the assigned worktree path/branch
     - instruction to implement only that task in that worktree, run relevant tests, and report results
     - instruction to keep the task implementation doc updated with progress/results/blockers
     - instruction to update task status/notes in `tasks.md` (or report back for orchestrator to update)
   - Record the mapping: task ID -> implementation doc -> worktree path/branch -> window/block IDs -> status.

   Default example (interactive OpenCode worker):

   ```sh
   rex window new "T2-api" -c "$worktree_dir" --focus=false --json -- opencode
   sleep 2  # wait for OpenCode to start
   rex send --submit -b <block-id> "/agents"        # slash command dropdown
   printf '\n' | rex send --submit -b <block-id>    # invoke /agents -> agent picker
   sleep 1
   rex send -b <block-id> "worker"                   # filter picker (no submit yet)
   sleep 1
   printf '\n' | rex send --submit -b <block-id>    # select worker
   sleep 1
   rex capture -b <block-id> --trim                  # confirm "Worker" in footer
   rex send --submit -b <block-id> "<task prompt>"
   ```

   Keep tab names short and task-specific (e.g., `T2-api`). The user may still handle permission prompts in the worker tab.

5. **Monitor and schedule**
   - Monitor worker tabs/output (`rex window ls --json`, `rex capture -b <block> --trim`).
   - If a worker is waiting on a permission prompt, let the user handle it in the interactive tab (or assist only if asked).
   - When a worker finishes:
     - collect result (what changed, tests run, blockers, commit/branch)
     - update the task's implementation doc with progress/results/blockers and final status
     - mark task `done` or `blocked` in `tasks.md` with brief notes (and keep link/reference to implementation doc)
     - free the worker slot (the worktree may remain for review/merge until handled)
     - start the next ready task(s), up to max workers
   - If a task fails/blocks, do not start tasks that depend on it; continue with other ready independent tasks.

6. **Handle completion**
   - Stop when all tasks are `done`, or when remaining tasks are blocked.
   - Provide a final summary: completed tasks, worktree/branch locations, commits/changes, test results, blocked items, and next actions.
   - If implementation occurred across parallel worktrees, verify integration (merge/cherry-pick as appropriate, then run relevant tests) before declaring completion.
   - Clean up worktrees/branches only when the user confirms they are no longer needed.

## Task prompt template for workers

Include this information when launching a worker:

```text
Implement <TASK_ID> from <spec-folder>/tasks.md for feature <feature-name>.
Read: <spec-folder>/requirements.md, <spec-folder>/tasks.md, and <spec-folder>/tasks/T<id>-<slug>.md.
Worktree: <worktree-path> (branch: <branch>). Work only in this worktree.
Scope: only <TASK_ID>. Respect dependencies and existing code patterns.
Do:
1) Implement the task in the assigned worktree.
2) Run the listed/appropriate tests.
3) Update <spec-folder>/tasks/T<id>-<slug>.md with progress, results, tests, blockers/follow-ups, and final status.
4) Update tasks.md status for <TASK_ID> with brief notes (done/blocked), worktree/branch, and link to the implementation doc.
5) Report: worktree/branch, files changed, tests run/results, risks, and whether commit-sized/reviewable.
Do not start other tasks. Do not modify other workers' worktrees.
```

## Tracking format

Keep progress in two places (spec lives with the feature in `~/Workspace/specs/<feature-slug>/`):

- **`tasks.md` (index):** status, dependencies, owner/worker, worktree/branch, link to implementation doc, short summary.
- **`tasks/T<id>-<slug>.md` (task detail):** implementation plan checklist, progress log entries, files changed, tests run, blockers/follow-ups, final result.

When updating tasks, keep notes concise:

- `Status: in_progress` when dispatched (update both files)
- `Status: done` when implemented and verified (update both files)
- `Status: blocked` with reason and blocker (update both files)
- Add brief notes: worker tab, worktree/branch, commit/PR ref (if any), tests run

## Safety / coordination

- Avoid assigning overlapping file areas to parallel workers.
- If `tasks.md` marks tasks parallel-safe but file overlap is discovered, serialize them.
- Do not exceed max workers.
- **Never share a worktree between concurrent workers.** One worktree per worker/task.
- For dependent tasks, ensure the worktree is based on the latest required dependency state.
- Keep changes aligned with requirements acceptance criteria.
- Prefer small, reviewable commits per task (matching tasks skill sizing).

## Completion checklist

- [ ] All non-blocked tasks dispatched in dependency order
- [ ] Max worker limit respected at all times
- [ ] Each worker used its own worktree/branch
- [ ] Each task has an implementation doc in `tasks/` with progress/results
- [ ] `tasks.md` reflects final statuses/notes
- [ ] Relevant tests/integration checks run
- [ ] User receives clear summary of outcomes, worktree locations, and blockers
