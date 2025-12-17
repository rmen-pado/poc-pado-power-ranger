# Security Policy

## Supported Versions

We release patches for security vulnerabilities for the following versions:

| Version | Supported          |
| ------- | ------------------ |
| 0.1.x   | :white_check_mark: |
| < 0.1   | :x:                |

*Note: Update this table as new versions are released.*

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues.**

### How to Report

If you discover a security vulnerability, please send an email to:

**security-eng@pado.co**

Include the following information:

- Type of vulnerability
- Full description of the issue
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

### What to Expect

- **Acknowledgment**: You will receive a response within 48 hours acknowledging receipt of your report
- **Updates**: We will send you regular updates about our progress
- **Timeline**: We aim to validate and address critical vulnerabilities within 7 days
- **Credit**: We will credit you in the security advisory (unless you prefer to remain anonymous)

## Security Best Practices

### For Users

#### Environment Variables

- **Never commit** `.env` files or files containing secrets to version control
- Use environment variables for sensitive configuration
- Rotate credentials regularly

#### Dependencies

- Keep dependencies up to date: `uv sync`
- Review `uv.lock` for known vulnerabilities
- Monitor security advisories for dependencies

### For Contributors

#### Pre-commit Hooks

Our pre-commit hooks include security checks:

```bash
# Install hooks
uv run pre-commit install

# Manual security scan
uv run pre-commit run --all-files
```

**Security hooks:**
- **AWS credential detection**: Prevents committing AWS keys
- **Private key detection**: Prevents committing SSH/PGP keys
- **Branch protection**: Prevents accidental commits to main

#### Secure Coding Practices

1. **Input Validation**
   - Validate all user input
   - Use Pydantic for type validation
   - Sanitize file paths

2. **Secrets Management**
   - Never hardcode credentials
   - Use environment variables
   - Use `.env` files (git-ignored)
   - Consider using secrets management tools

3. **Dependency Security**
   - Pin dependencies in `pyproject.toml`
   - Review dependency updates for security issues
   - Use `uv lock` to maintain consistent dependencies

4. **Code Review**
   - All code changes require review
   - Security-sensitive changes require extra scrutiny
   - Use type hints to prevent type-related vulnerabilities

#### Configuration Security

**TOML Configuration Files**

- Don't store secrets in TOML config files committed to git
- Use environment variables for sensitive values
- Example:

```toml
# ❌ DON'T: Store secrets in config
[api]
api_key = "secret-key-12345"

# ✅ DO: Reference environment variables
[api]
# API key loaded from API_KEY environment variable
```

**Environment Variables**

Sensitive settings can be set via environment:

```bash
export PADO_DEBUG=false
export PLUGIN_NAME=my_plugin
# Keep secrets out of version control
export API_KEY="your-secret-key"
```

## Known Security Considerations

### Docker Container Security


**Container runs as non-root user**
- User: `appuser` (UID 1000)
- All files owned by non-root user
- Prevents privilege escalation attacks

**Environment Variable Security**
- Never pass secrets directly in docker-compose.yml
- Use `.env` file (git-ignored) for sensitive values
- Example:
  ```bash
  # .env file (not committed to git)
  POSTGRES_PASSWORD=your-secure-password
  API_KEY=your-api-key
  ```

**Health Checks**
- Container includes basic health check
- Consider customizing for your application's needs
- Monitor health status in production

**Image Updates**
- Regularly update base image: `python:3.14-slim`
- Rebuild images after security updates
- Use image scanning tools in CI/CD


### Application Security

**Default Configuration**
- No default credentials included
- All secrets must be configured via environment variables
- Type hints used throughout for type safety

**Known Limitations**
- Health check is basic Python import check
- No rate limiting implemented (add if building API)
- No input sanitization by default (implement as needed)

## Security Updates

### Changelog

Security-related updates are documented in [CHANGELOG.md](CHANGELOG.md) with `[SECURITY]` tags.

### Notifications

- Security advisories are published via GitHub Security Advisories
- Critical vulnerabilities are announced via project releases
- Subscribe to repository releases for notifications

## Dependency Security

### Automated Checks

We use automated tools to monitor dependencies:

- Pre-commit hooks scan for known vulnerabilities
- Regular dependency updates
- Lock file (`uv.lock`) ensures reproducible builds

### Manual Review

```bash
# Update dependencies
uv sync

# Review changes
git diff uv.lock

# Run tests with new dependencies
uv run pytest
```

## Docker Security

### Image Security

- Base image: `python:3.14-slim`
- Minimal attack surface
- Regular base image updates
- Non-root user execution

### Best Practices

**Container Hardening**
1. Run as non-root user (already configured)
2. Use read-only filesystems where possible
3. Limit container capabilities
4. Set resource limits (CPU, memory)
5. Use secrets management for sensitive data

**Network Security**
1. Only expose necessary ports
2. Use internal networks for service communication
3. Implement TLS/SSL for external APIs
4. Use environment variables for configuration

**Scanning and Monitoring**
1. Scan images for vulnerabilities regularly
2. Monitor container logs for suspicious activity
3. Update base images promptly
4. Use official Python base images only

## Compliance

### Data Privacy

- No user data is collected by default
- Implement privacy-by-design principles
- Document any data collection in your application
- Follow GDPR/CCPA guidelines if handling user data

### Logging

- Logs may contain sensitive information
- Configure log levels appropriately
- Secure log storage and access
- Sanitize logs before sharing
- Never log secrets, passwords, or API keys
- Use structured logging for better security monitoring

## Security Checklist for Developers

Before submitting code, ensure:

- [ ] No hardcoded credentials or secrets
- [ ] Input validation for all external data
- [ ] Error handling doesn't leak sensitive info
- [ ] File paths are validated and sanitized
- [ ] Dependencies are pinned and reviewed
- [ ] Tests cover security scenarios
- [ ] Documentation includes security considerations
- [ ] Pre-commit hooks are passing
- [ ] No secrets in commit history
- [ ] Environment variables used for configuration
- [ ] Type hints used for type safety
- [ ] SQL injection prevention (if using databases)
- [ ] XSS prevention (if building web apps)
- [ ] CSRF protection (if building web apps)

## Security Tools

### Pre-commit Hooks

```bash
# Install
uv run pre-commit install

# Run security checks
uv run pre-commit run detect-aws-credentials --all-files
uv run pre-commit run detect-private-key --all-files
```

### Testing

```bash
# Comprehensive tests catch security issues
uv run pytest
uv run coverage report
```

## Disclosure Policy

- **Responsible disclosure** is appreciated
- We will work with reporters to address issues
- Public disclosure after fix is available
- Credit given to reporters in security advisories

## Contact

For security issues: **security-eng@pado.co**

For general questions: Open an issue on GitHub

---

**Last updated**: 2025-11-17

---

*This security policy should be reviewed and updated regularly as the project evolves.* 
