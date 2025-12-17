# pado-power-ranger

**Multi-platform power and energy monitoring system that auto-detects hardware and uses appropriate monitoring tools.**

The power ranger collects power and energy telemetry from hosts running a variety of processors/architectures - CPUs (Intel, AMD, ARM), GPUs (NVIDIA, AMD), and servers (via Redfish/IPMI).

## Features

### Power Monitoring
- ⚡ **Multi-Platform Support**: CPUs, GPUs, and server-level monitoring
- 🔍 **Auto-Detection**: Automatically detects hardware and selects optimal monitors
- 🎭 **Mock Mode**: Full local development without specialized hardware
- 📊 **Multiple Export Formats**: Prometheus, JSON, CSV
- 🔌 **Flexible Architecture**: Easy to extend with new platforms

### Supported Hardware
- **CPUs**: Intel / AMD RAPL, ARM sensors
- **GPUs**: NVIDIA (NVML, nvidia-smi, DCGM), AMD (ROCm)
- **Servers**: Redfish API, IPMI/BMC

### Development
- 🚀 Modern Python 3.14+ project structure
- 📦 Fast dependency management with [uv](https://docs.astral.sh/uv/)
- ✅ Pre-configured testing with pytest
- 🔍 Code quality with Ruff (linting + formatting)
- 🔒 Pre-commit hooks for code quality and security
- 🤖 Claude Code integration with specialized agents
- 🐳 Docker support with DCGM + Prometheus + Grafana

## Prerequisites

- Python 3.14+
- [uv](https://docs.astral.sh/uv/) - Fast Python package installer
- (Optional) [direnv](https://direnv.net/) - Automatic environment management
- (Optional) [Docker](https://www.docker.com/) - For containerized deployment

## Quick Start

### 1. Install Dependencies

```bash
# Using uv (recommended)
uv sync

# This will create a virtual environment and install all dependencies
```

### 2. Activate Environment

**Option A: Using direnv (automatic)**
```bash
# Install direnv
brew install direnv  # macOS
# or: apt-get install direnv  # Linux

# Allow the .envrc file
direnv allow

# Environment activates automatically when you cd into the project!
```

**Option B: Manual activation**
```bash
source .venv/bin/activate  # Unix/macOS
# or
.venv\Scripts\activate  # Windows
```

### 3. Run Power Monitoring

The system **auto-detects** your hardware and runs in **mock mode** by default if no specialized hardware is available:

```bash
# Auto-detect hardware and start monitoring
uv run python -m pado_power_ranger monitor

# Monitor with specific settings
uv run python -m pado_power_ranger monitor --duration 60 --interval 1000

# Run in mock mode (for development without GPUs)
uv run python -m pado_power_ranger monitor --mock

# Compare different monitoring approaches
uv run python -m pado_power_ranger compare
```

### 4. Try Examples

```bash
# List available examples
uv run python -m pado_power_ranger examples list

# Run GPU monitoring example (works in mock mode)
uv run python examples/gpu/nvml_example.py

# Run CPU monitoring example
uv run python examples/cpu/rapl_example.py

# Run unified multi-platform example
uv run python examples/unified/auto_detect_example.py
```


## Development

### Code Quality

This project uses several tools to maintain code quality:

```bash
# Format code with Ruff
make format
# or: uv run ruff format src/ tests/

# Lint code with Ruff
make lint
# or: uv run ruff check src/ tests/

# Run both linting and formatting
make lint format
```

### Testing

```bash
# Run all tests
make test
# or: uv run pytest

# Run tests with coverage
make coverage
# or: uv run coverage run -m pytest && uv run coverage report

# Run specific test file
uv run pytest tests/test_main.py

# Run tests matching a pattern
uv run pytest -k "test_specific_function"
```

### Pre-commit Hooks

This project uses pre-commit hooks to ensure code quality before commits:

```bash
# Install pre-commit hooks (first time only)
uv run pre-commit install

# Run hooks manually on all files
uv run pre-commit run --all-files

# Update hooks to latest versions
uv run pre-commit autoupdate
```

The hooks will automatically:
- ✅ Format code with Ruff
- ✅ Lint code with Ruff
- ✅ Check for common issues (trailing whitespace, YAML/TOML syntax, etc.)
- ✅ Detect secrets (AWS credentials, private keys)
- ✅ Prevent commits to main branch
- ✅ Run tests before push (on `git push`)

### Make Commands

```bash
# See all available commands
make help

# Common commands:
make test        # Run tests
make coverage    # Run tests with coverage
make lint        # Lint code
make format      # Format code
make clean       # Clean build artifacts
make docker-build  # Build Docker image
make docker-up     # Start containers
make docker-down   # Stop containers
make docker-logs   # View container logs
```

## Project Structure

```
pado_power_ranger/
├── src/
│   └── pado_power_ranger/
│       └── __init__.py          # Main application code
├── tests/
│   └── test_main.py             # Test files
├── docs/                        # Documentation
├── .claude/
│   ├── agents/                  # Claude Code agents
│   ├── commands/                # Custom commands
│   └── settings.json            # Claude settings
├── .vscode/
│   └── settings.json            # VS Code settings
├── Dockerfile                   # Docker configuration
├── docker-compose.yml           # Docker Compose setup
├── .dockerignore                # Docker ignore patterns
├── .envrc                       # direnv configuration
├── .gitignore                   # Git ignore patterns
├── .pre-commit-config.yaml      # Pre-commit hooks
├── .python-version              # Python version
├── CLAUDE.md                    # Claude Code guidance
├── Makefile                     # Development commands
├── pyproject.toml               # Project configuration
└── README.md                    # This file
```

## Adding Dependencies

```bash
# Add a runtime dependency
uv add <package-name>

# Add a development dependency
uv add --group dev <package-name>

# Add a test dependency
uv add --group test <package-name>

# Remove a dependency
uv remove <package-name>

# Update all dependencies
uv sync --upgrade
```

## Docker Deployment

### Building and Running

```bash
# Build the image
docker-compose build

# Run in detached mode
docker-compose up -d

# View logs
docker-compose logs -f

# Stop containers
docker-compose down
```

### Docker Configuration

The Dockerfile uses multi-stage builds for optimal image size and security:
- ✅ Non-root user (`appuser`)
- ✅ Health checks configured
- ✅ Minimal base image (Python slim)
- ✅ Production dependencies only

### Environment Variables

To configure the database or other services, create a `.env` file:

```bash
# .env
POSTGRES_USER=myuser
POSTGRES_PASSWORD=secure_password_here
POSTGRES_DB=pado_power_ranger
```

**Security Note**: Never commit `.env` files to version control!

## Claude Code Integration

This project includes Claude Code integration with specialized agents and custom commands.

### Agents

Specialized agents available for complex tasks:

- **senior-code-reviewer**: Expert code review and quality analysis
- **senior-data-scientist**: Data science and ML guidance
- **expert-debugger**: Debugging and troubleshooting

### Commands

Custom slash commands to streamline your workflow:

- `/catchup`: Read all changed files in your git branch to understand recent work
- `/create-pr`: Create a GitHub pull request for the current branch with proper formatting
- `/fix-github-issue`: Complete workflow for fixing a GitHub issue from branch creation to PR
- `/optimize`: Guidelines and workflow for performance optimization
- `/save-and-resume`: Save current work progress to resume later in a new session

Use these commands by typing them in Claude Code (e.g., `/catchup` or `/fix-github-issue 123`).

See `.claude/` directory for agent definitions and command implementations.

## Contributing

1. Create a new branch for your feature: `git checkout -b feature/my-feature`
2. Make your changes and ensure tests pass: `make test`
3. Run code quality checks: `make lint format`
4. Commit your changes (pre-commit hooks will run automatically)
5. Push to your branch: `git push origin feature/my-feature`
6. Create a pull request

## Troubleshooting

### Common Issues

**Issue**: `uv: command not found`
```bash
# Install uv
pip install uv
# or: curl -LsSf https://astral.sh/uv/install.sh | sh
```

**Issue**: `ModuleNotFoundError` when importing
```bash
# Ensure you're using uv run or have activated the virtual environment
uv run python -m pado_power_ranger
# or activate the venv first:
source .venv/bin/activate
```

**Issue**: Pre-commit hooks failing
```bash
# Run hooks manually to see detailed errors
uv run pre-commit run --all-files

# Update hooks
uv run pre-commit autoupdate
```

**Issue**: Docker permission errors
```bash
# The container runs as non-root user (appuser)
# Ensure file permissions allow read access
chmod -R 755 src/
```

## License

See [LICENSE](LICENSE) file for details.

## Support

For issues, questions, or contributions, please refer to the project's issue tracker.
