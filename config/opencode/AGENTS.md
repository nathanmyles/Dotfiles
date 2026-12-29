## File access (MUST follow)
- NEVER read or modify files via shell commands like `cat`, `sed`, `head`, `tail`, `echo >`, heredocs, `tee`, `awk -i`, `perl -i`, or similar.
- Read files with the `read` tool.
- Create or overwrite files with the `write` tool.
- Make targeted changes with the `edit` tool.
- Use shell only when there is no dedicated tool (e.g. git, tests, builds, running programs).

## Worktrees

- make worktrees in ~/Worktrees

