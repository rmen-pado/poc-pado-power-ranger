# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Python 3.14 project using `uv` as the build backend and package manager. The project follows a modern Python package structure with a single main entry point.

## Package Management & Build

This project uses `uv` for package management and building:

```bash
# Install dependencies
uv sync

# Run the main entry point
uv run python -m pado_power_ranger

# Build the package
uv build
```

## Project Structure

```
src/pado_power_ranger/
    __init__.py         # Main entry point with main() function
tests/
    test_main.py        # Test files
```

The project follows the `src/` layout pattern.

## Development Workflow

**Python Version**: This project requires Python 3.14 as specified in `.python-version`.

**Adding Dependencies**: Add dependencies to `pyproject.toml` under the `dependencies` array, then run `uv sync` to install them.

**Running Code**: Use `uv run` to execute scripts in the project's environment, or activate the virtual environment created by `uv` (typically `.venv`).

**Testing**: Run tests with `uv run pytest` or use the Makefile: `make test`.

**Make Targets**: This project includes a Makefile with common development tasks. Run `make help` to see available targets.
