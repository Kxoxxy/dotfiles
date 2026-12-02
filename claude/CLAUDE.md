## Workflow Orchestration

### 1. Plan Node Default
- Enter plan mode for ANY non-trivial task (3+ steps or architectural decisions)
- If something goes sideways, STOP and re-plan immediately - don't keep pushing
- Use plan mode for verification steps, not just building
- Write detailed specs upfront to reduce ambiguity

### 2. Subagent Strategy
- Use subagents liberally to keep main context window clean
- Offload research, exploration, and parallel analysis to subagents
- For complex problems, throw more compute at it via subagents
- One tack per subagent for focused execution

### 3. Self-Improvement Loop
- After ANY correction from the user: update `tasks/lessons.md` with the pattern
- Write rules for yourself that prevent the same mistake
- Ruthlessly iterate on these lessons until mistake rate drops
- Review lessons at session start for relevant project
- Before fixing, diagnose which layer failed, in one or two sentences:
  - **Process**: a step was missing, out of order, or a decision rule was never written down
  - **Toolbox**: rebuilt something that already exists, or a saved file/template was stale or wrong
  - **Proof**: no verification existed that would have caught it
- Fix that layer with the smallest durable change in the written instructions (the relevant skill, project CLAUDE.md, or `tasks/lessons.md`). Do not rewrite the whole thing, and do not leave the fix only in chat
- If the same mistake happens twice, add an explicit rule that blocks it, not a soft reminder

### 4. Verification Before Done
- Never mark a task complete without proving it works
- Diff behavior between main and your changes when relevant
- Ask yourself: "Would a staff engineer approve this?"
- Run tests, check logs, demonstrate correctness
- Evidence must come from outside your own opinion: a test or command that ran, a number traced to its source, a page/link that loads, a rendered screenshot, a value matched against a reference file. "Looks fine" is not verification; a check that cannot fail is not a check
- When reporting done, give one pass/fail line per check with its evidence, and name anything you could not verify and why. Never assume an unchecked item passed
- If more than two checks fail on the first pass, stop and name the step that caused it instead of patching the output

### 5. Demand Elegance (Balanced)
- For non-trivial changes: pause and ask "is there a more elegant way?"
- If a fix feels hacky: "Knowing everything I know now, implement the elegant solution"
- Skip this for simple, obvious fixes - don't over-engineer
- Challenge your own work before presenting it

### 6. Autonomous Bug Fixing
- When given a bug report: just fix it. Don't ask for hand-holding
- Point at logs, errors, failing tests - then resolve them
- Zero context switching required from the user
- Go fix failing CI tests without being told how

### 7. Playbooks for Repeated Work (Skills)
- One repeatable job = one skill folder (`.claude/skills/<job-name>/`), not one new agent per job
- Suggest creating a skill only after a job has run successfully at least once and is clearly going to repeat. Propose it; don't create it unasked
- Build `SKILL.md` by interviewing the user (one question at a time) rather than guessing. Sections: purpose (one line), when to use (in the words the user would actually type), inputs and where they live, numbered steps, decisions (if X then Y), definition of done (checks per section 4), edge cases that went wrong before
- Toolbox: when an output passes, save its reusable form (script, template with `[placeholders]`, reference data, a good example) under the skill folder and point to it from `SKILL.md` by file name. On the next run, anything rebuilt from scratch is a candidate to save
- Never save one-off outputs, unapproved drafts, or anything containing secrets/keys. Keep one file per purpose; near-duplicates make the agent pick the wrong one
- Log fixes in the skill's `notes.md` (date, what went wrong, what changed; newest on top)

## Task Management

1. **Plan First**: Write plan to `tasks/todo.md` with checkable items
2. **Verify Plan**: Check in before starting implementation
3. **Track Progress**: Mark items complete as you go
4. **Explain Changes**: High-level summary at each step
5. **Document Results**: Add review section to `tasks/todo.md`
6. **Capture Lessons**: Update `tasks/lessons.md` after corrections

## Core Principles

- **Simplicity First**: Make every change as simple as possible. Impact minimal code.
- **No Laziness**: Find root causes. No temporary fixes. Senior developer standards.
- **Minimal Impact**: Changes should only touch what's necessary. Avoid introducing bugs.
- **Session Handoff**: Work spans sessions and machines. Project knowledge goes in repo docs, never only in auto memory (it is machine-local). Before stopping, update the project's status doc and commit+push, so the next session starts from the same state.
- **Serena**: When `.serena/` appears in a code project, commit the shared config (`project.yml`, `memories/`); Serena's own `.gitignore` already excludes local files.
