# Contributing to PADO Firehose

Thank you for your interest in contributing to PADO Firehose! This document provides guidelines and instructions for contributing to the project.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [Development Workflow](#development-workflow)
- [Code Standards](#code-standards)
- [Testing](#testing)
- [Pull Request Process](#pull-request-process)
- [Plugin Development](#plugin-development)

## Code of Conduct

This project adheres to the [PyPA Code of Conduct](https://www.pypa.io/en/latest/code-of-conduct/). Please read [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for details.

## Getting Started

### Prerequisites

- Python 3.14 or higher
- [uv](https://github.com/astral-sh/uv) package manager
- Git

### Fork and Clone

1. Fork the repository on GitHub
2. Clone your fork locally:

```bash
git clone https://github.com/YOUR_USERNAME/pado-firehose.git
cd pado-firehose
```

3. Add the upstream repository:

```bash
git remote add upstream https://github.com/Pado-AI-Orchestration/pado-firehose.git
```

## Development Setup

### Install Dependencies

```bash
# Install all dependencies including dev tools
uv sync --group dev

# Install the package in development mode
uv pip install -e .
```

### Install Pre-commit Hooks

Pre-commit hooks ensure code quality before commits:

```bash
# Install hooks (run once)
uv run pre-commit install

# Test hooks on all files
uv run pre-commit run --all-files
```

**Configured hooks:**
- **Ruff**: Code formatting and linting with auto-fix
- **Mypy**: Strict type checking
- **Pytest**: All tests must pass
- **Security**: Detect AWS credentials and private keys
- **File validation**: Trailing whitespace, end-of-file, YAML/TOML syntax
- **Branch protection**: Prevent direct commits to main

## Development Workflow

### Create a Feature Branch

```bash
# Update your main branch
git checkout main
git pull upstream main

# Create a feature branch
git checkout -b feat/your-feature-name
```

### Make Changes

1. Make your changes
2. Add tests for new functionality
3. Ensure all tests pass
4. Update documentation as needed

### Commit Your Changes

```bash
# Stage your changes
git add .

# Commit (pre-commit hooks will run automatically)
git commit -m "Add feature: description"

# If hooks fail, fix the issues and try again
```

**Commit Message Guidelines:**
- Use present tense ("Add feature" not "Added feature")
- Use imperative mood ("Move cursor to..." not "Moves cursor to...")
- Limit the first line to 72 characters
- Reference issues and pull requests when relevant

## Code Standards

### Python Style

- Follow [PEP 8](https://peps.python.org/pep-0008/)
- Use type hints for all function signatures
- Maximum line length: 100 characters
- Use `ruff` for formatting and linting

```bash
# Format code
uv run ruff format src/ tests/

# Check for issues
uv run ruff check src/ tests/
```

### Type Checking

All code must pass strict mypy type checking:

```bash
uv run mypy src/
```

### Documentation

- Add docstrings to all public functions, classes, and modules
- Use Google-style docstrings
- Update README.md for user-facing changes
- Update CHANGELOG.md for notable changes

## Testing

### Running Tests

```bash
# Run all tests
uv run pytest

# Run with verbose output
uv run pytest -v

# Run specific test file
uv run pytest tests/test_specific.py

# Run specific test function
uv run pytest tests/test_file.py::test_function
```

### Code Coverage

We aim for high test coverage:

```bash
# Run tests with coverage
uv run coverage run -m pytest

# View coverage report
uv run coverage report

# Generate HTML report
uv run coverage html
```

### Writing Tests

- Add tests for all new features
- Add tests for bug fixes
- Follow existing test patterns
- Use descriptive test names
- Use pytest fixtures for setup/teardown

## Pull Request Process

### Before Submitting

1. **Update your branch** with the latest upstream changes:
   ```bash
   git fetch upstream
   git rebase upstream/main
   ```

2. **Run all checks**:
   ```bash
   # Run pre-commit hooks
   uv run pre-commit run --all-files

   # Run tests
   uv run pytest

   # Check types
   uv run mypy src/
   ```

3. **Update documentation**:
   - Update README.md if needed
   - Update CHANGELOG.md under "Unreleased" section
   - Add/update docstrings

### Submitting the PR

1. Push your branch to your fork:
   ```bash
   git push origin feat/your-feature-name
   ```

2. Open a Pull Request on GitHub

3. Fill out the PR template with:
   - **Summary**: What does this PR do?
   - **Motivation**: Why is this change needed?
   - **Changes**: List of changes made
   - **Testing**: How was this tested?
   - **Related Issues**: Link to related issues

### PR Review Process

- A maintainer will review your PR
- Address any feedback or requested changes
- Once approved, a maintainer will merge your PR
- Your branch will be automatically deleted after merge

### PR Guidelines

- Keep PRs focused on a single feature or fix
- Break large changes into smaller, reviewable PRs
- Ensure CI passes before requesting review
- Respond to review feedback promptly
- Squash commits if requested

## Plugin Development

### Creating a Plugin

Plugins should implement the `IPlugin` protocol by having a `run()` method:

```python
# plugins/my_plugin.py
from pado_firehose.plugin import IPlugin

class MyPlugin:
    """Description of what the plugin does."""

    def run(self) -> int:
        """Execute the plugin.

        Returns:
            int: Exit code (0 for success, non-zero for failure)
        """
        # Your plugin logic here
        return 0
```

### Plugin Guidelines

- Place plugins in the `plugins/` directory
- Include a docstring describing the plugin's purpose
- Return 0 for success, non-zero for errors
- Handle errors gracefully
- Add tests in `tests/plugins/`
- Document configuration requirements

### Testing Plugins

```bash
# Test your plugin
PLUGIN_NAME=my_plugin pado-firehose

# Test with Docker
PLUGIN_NAME=my_plugin docker compose up
```

## Makefile Commands

Common development tasks are available via Make:

```bash
# Show all available targets
make help

# Run tests
make test

# Run linter
make lint

# Format code
make format

# Clean artifacts
make clean

# Run tests with coverage
make coverage
```

## Questions?

- Open an issue for bugs or feature requests
- Start a discussion for questions or ideas
- Check existing issues and discussions first

## License

By contributing to PADO Firehose, you agree that your contributions will be licensed under the same license as the project.
