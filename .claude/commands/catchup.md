Read all changed files in the current git branch to understand recent work.

Workflow:

1. **Identify Changed Files**:
   - Get list of changed files: `git diff --name-only main...HEAD`
   - Or compare against another branch: `git diff --name-only <base-branch>...HEAD`

2. **Review Commit History**:
   - Show recent commits: `git log --oneline main..HEAD`
   - Detailed view: `git log -p main..HEAD`

3. **Read Changed Files**:
   - Read each modified file to understand changes
   - Focus on files relevant to current work
   - Note new files, deleted files, and modifications

4. **Summarize Changes**:
   - Provide brief summary of what changed
   - Highlight key modifications and their purpose
   - Note any patterns or themes in the changes

5. **Context for Next Steps**:
   - Identify incomplete work or TODOs
   - Suggest areas that may need attention
   - Flag potential issues or conflicts

Tips:
- Use `git diff --stat main...HEAD` for a quick overview
- Check `git diff main...HEAD` to see actual code changes
- Review commit messages for context on why changes were made
- Use this command when returning to work after a break or switching branches
