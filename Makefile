.PHONY: clean test coverage lint format help docker-build docker-up docker-down docker-logs

help:
	@echo "Available targets:"
	@echo "  clean    - Remove Python interpreter created artifacts"
	@echo "  test     - Run tests with pytest"
	@echo "  coverage - Run tests with coverage report"
	@echo "  lint     - Run ruff linter"
	@echo "  format   - Format code with ruff"
	@echo "  docker-build - Build Docker image"
	@echo "  docker-up    - Start Docker containers"
	@echo "  docker-down  - Stop Docker containers"
	@echo "  docker-logs  - View Docker container logs"


clean:
	@echo "Cleaning Python artifacts..."
	find . -type f -name '*.py[co]' -delete
	find . -type d -name '__pycache__' -delete
	find . -type d -name '*.egg-info' -exec rm -rf {} +
	rm -rf build/
	rm -rf dist/
	rm -rf .pytest_cache/
	rm -rf .ruff_cache/
	rm -rf htmlcov/
	rm -f .coverage
	@echo "Clean complete!"

test:
	uv run pytest

coverage:
	uv run coverage run -m pytest
	uv run coverage report

lint:
	uv run ruff check src/ tests/

format:
	uv run ruff format src/ tests/

docker-build:
	docker-compose build

docker-up:
	docker-compose up -d

docker-down:
	docker-compose down

docker-logs:
	docker-compose logs -f

