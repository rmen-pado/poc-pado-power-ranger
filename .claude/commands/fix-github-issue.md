Analyze and fix the GitHub issue: $ARGUMENTS.

Workflow:

1. **Review Issue**: Use `gh issue view $ARGUMENTS` to get issue details
2. **Analyze**: Understand the problem and search the codebase for relevant files
3. **Plan**: Prepare a solution plan and get user approval
4. **Branch**: Create a feature branch: `git checkout -b fix/issue-$ARGUMENTS`
5. **Implement**: Make necessary changes to fix the issue
6. **Test**: Write and run tests to verify the fix (`make test`)
7. **Quality Check**: Run linting and formatting (`make lint format`)
8. **Commit**: Make small, atomic commits with clear, descriptive messages
9. **Create PR**: Use `/create-pr` command to finalize and submit the pull request

Tips:
- Use the GitHub CLI (`gh`) for all GitHub operations
- Consider using the senior-code-reviewer agent before creating PR
- Run the full test suite before pushing
- Consider security implications for sensitive changes
- Do not mention use of Claude in commit messages