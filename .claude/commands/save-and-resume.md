Save current work progress to resume later in a new session.

Workflow:

1. **Gather Current State**:
   - Review the current todo list (if any)
   - Summarize what has been completed
   - Identify what's in progress
   - List what remains to be done

2. **Create Checkpoint File**:
   - Write to: `.claude/CHECKPOINT.md`
   - Include:
     * Date and time of checkpoint
     * Current task/goal
     * Completed work summary
     * In-progress items
     * Planned next steps
     * Important context or decisions made
     * Relevant file paths and line numbers
     * Any blockers or issues

3. **Checkpoint Template**:
   ```markdown
   # Claude Code Checkpoint

   **Date**: YYYY-MM-DD HH:MM
   **Session Goal**: [Main objective]

   ## Completed ✅
   - [x] Task 1
   - [x] Task 2

   ## In Progress 🔄
   - [ ] Task 3 (70% complete - need to finish X)

   ## Todo 📋
   - [ ] Task 4
   - [ ] Task 5

   ## Context & Decisions
   - Key decision made: ...
   - Important file: `path/to/file.py:123`
   - Note: ...

   ## Blockers ⚠️
   - Issue: ...
   - Waiting on: ...

   ## Next Session
   Start by reading this checkpoint file to continue where we left off.
   ```

4. **Save Checkpoint**:
   - Write the checkpoint file
   - Confirm file was created successfully
   - Provide path to checkpoint file

5. **Instructions for Next Session**:
   Tell the user to start the next session with:
   ```
   Please read .claude/CHECKPOINT.md and continue from where we left off.
   ```

Tips:
- Create checkpoints before long breaks or context-heavy work
- Include specific file paths and line numbers for easy reference
- Note any architectural decisions or trade-offs discussed
- Update checkpoint file if significant progress is made
- Delete or archive old checkpoints after resuming work
