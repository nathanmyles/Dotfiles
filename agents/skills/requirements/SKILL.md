---
name: requirements
description: Turn a requested feature or piece of work into clear user stories with acceptance criteria, then produce an approved requirements markdown document in the central spec repo.
---

# Requirements

Use this skill to flush out what needs to be built before planning tasks or writing code.

## Goal

Produce a `requirements.md` that captures the problem, scope, user stories, and acceptance criteria clearly enough that tasks can be planned from it.

## Default spec location

- Central spec repo: `~/Workspace/specs`
- Feature folder: `~/Workspace/specs/<feature-slug>/`
- Output file: `~/Workspace/specs/<feature-slug>/requirements.md`

If the user specifies a different spec location, use it. If `~/Workspace/specs` does not exist, create it (and initialize a git repo there if appropriate).

## Workflow

1. **Understand the request**
   - Identify the feature/work name, target users, and the problem being solved.
   - Inspect relevant code/docs only as needed to ground the requirements in reality.
   - Ask concise clarifying questions when ambiguity would change scope or acceptance criteria. Do not guess on important product decisions.

2. **Define scope**
   - Write a short problem statement and goal.
   - List in-scope and out-of-scope items.
   - Note assumptions, constraints, and dependencies.

3. **Write user stories**
   - Use the format: `As a <type of user>, I want <capability>, so that <benefit>.`
   - Keep stories small and testable.
   - Cover primary flows, edge cases, and failure/permission cases when relevant.

4. **Add acceptance criteria**
   - For each story, add concrete acceptance criteria.
   - Prefer checklist items that can be verified.
   - Include non-functional criteria when relevant (performance, security, accessibility, compatibility, observability).

5. **Produce the document**
   - Create/update `requirements.md` in the feature folder.
   - Use the template below.
   - Keep language specific and implementation-agnostic unless the user requested technical constraints.

6. **Get approval**
   - Summarize the key decisions and open questions.
   - Ask the user to approve the requirements document.
   - Do not move to task planning until the requirements are approved (or the user explicitly asks to proceed).

## `requirements.md` template

```md
# <Feature Name> Requirements

## Status
- Draft | Approved
- Owner: <name/user>
- Last updated: <YYYY-MM-DD>

## Problem
<What problem are we solving and why now?>

## Goal
<What outcome should this work achieve?>

## In Scope
- 

## Out of Scope
- 

## Assumptions
- 

## Constraints / Dependencies
- 

## User Stories

### US-1: <short title>
**Story:** As a <user>, I want <capability>, so that <benefit>.

**Acceptance Criteria**
- [ ] 
- [ ] 

### US-2: <short title>
**Story:** As a <user>, I want <capability>, so that <benefit>.

**Acceptance Criteria**
- [ ] 
- [ ] 

## Edge Cases / Risks
- 

## Open Questions
- 

## Approval
- [ ] User approved requirements
```

## Quality bar

- Stories are user-focused, not just implementation tasks.
- Acceptance criteria are observable and testable.
- Scope boundaries are explicit.
- Open questions are visible instead of hidden assumptions.
- The document is ready to feed directly into the `tasks` skill.
