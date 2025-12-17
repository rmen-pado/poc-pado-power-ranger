Create a GitHub pull request for the current branch.

Pre-requisites:
- Changes are committed
- Tests pass (`make test`)
- Code is formatted and linted (`make lint format`)

Workflow:

1. **Review Changes**:
   - Check staged/committed changes: `git status` and `git log`
   - Optionally use the senior-code-reviewer agent for review

2. **Push Branch**:
   - Push to remote: `git push -u origin <branch-name>`
   - Or: `git push` if branch already tracks remote

3. **Create PR**:
   - Interactive: `gh pr create --web`
   - CLI: `gh pr create --title "Title" --body "Description"`

4. **PR Description Template**:
   ```markdown
   ## Summary
   Brief description of what this PR does

   ## Changes
   - List key changes made
   - Include relevant context

   ## Testing
   - How was this tested?
   - What tests were added/updated?

   ## Related Issues
   - Fixes #123
   - Closes #456
   ```

Tips:
- Link issues with "Fixes #123" or "Closes #123" for auto-closing
- Use `--draft` flag for work-in-progress PRs
- Add labels with `--label bug,enhancement`
- Request reviewers with `--reviewer username`
