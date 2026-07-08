# Contributing to Enterprise DevSecOps CI/CD Platform

Thank you for your interest in contributing! This project is a portfolio and learning resource demonstrating DevSecOps practices. Contributions that improve the pipeline, documentation, or security posture are welcome.

---

## Getting Started

### Prerequisites

- Docker and Docker Compose
- Node.js 20+
- Git
- (Optional) AWS account for full infrastructure deployment

### Local Setup

```bash
# 1. Fork and clone the repository
git clone https://github.com/adarsh062/devsecops-security-pipeline.git
cd devsecops-security-pipeline

# 2. Copy environment variables
cp .env.example .env

# 3. Start the application locally
docker compose up -d

# 4. Access the app at http://localhost:3000
# Access SonarQube at http://localhost:9000 (admin/admin)
```

---

## Development Workflow

```
main            ← Protected branch, requires PR + review
  └── develop   ← Integration branch for features
        └── feature/your-feature-name  ← Your work branch
```

1. Fork the repository
2. Create a branch from `develop`: `git checkout -b feature/your-feature-name`
3. Make your changes
4. Run local security checks (see below)
5. Push and open a Pull Request to `develop`

---

## Security Requirements for Pull Requests

All PRs must pass the GitHub Actions CI pipeline, which includes:

- ✅ **Gitleaks** — No secrets in code or git history
- ✅ **Semgrep** — No new SAST findings (or documented false positives)
- ✅ **SonarQube** — Quality gate passes
- ✅ **Trivy** — No new HIGH/CRITICAL CVEs introduced

Run these checks locally before pushing:

```bash
# Secret scanning
gitleaks detect --source . --exit-code 1

# SAST
semgrep scan --config=p/default src/

# Dependency vulnerabilities
npm audit --audit-level=high

# Trivy filesystem scan
trivy fs --severity HIGH,CRITICAL .
```

---

## Commit Message Convention

Use the following prefixes:

| Prefix | When to use |
|--------|-------------|
| `feat:` | New feature or pipeline stage |
| `fix:` | Bug fix |
| `docs:` | Documentation changes only |
| `security:` | Security improvement or vulnerability fix |
| `refactor:` | Code restructuring without behavior change |
| `ci:` | Changes to CI/CD pipeline or GitHub Actions |
| `infra:` | Terraform or infrastructure changes |

Examples:
```
feat: add Semgrep SAST stage to Jenkinsfile
security: upgrade nginx base image to fix CVE-2024-XXXX
docs: add troubleshooting section to README
infra: extract Terraform hardcoded values to variables.tf
```

---

## What Makes a Good Contribution

Good contributions for this portfolio project:
- Improve the security scanning coverage or accuracy
- Fix real issues (broken commands, outdated tool versions)
- Improve documentation clarity and accuracy
- Add missing Terraform outputs or variables
- Improve Kubernetes manifest security posture
- Fix typos or incorrect instructions in the README

Please **avoid**:
- Adding tools or technologies not listed in the architecture
- Refactoring working code without a clear reason
- Adding unnecessary complexity

---

## Pull Request Checklist

Before submitting your PR:

- [ ] Code follows the existing style and conventions
- [ ] No hardcoded credentials, tokens, or sensitive values
- [ ] Gitleaks scan passes locally
- [ ] Updated README or documentation if your change affects usage
- [ ] PR description explains what changed and why
- [ ] Linked to a relevant issue (if applicable)

---

## Questions?

Open a GitHub Discussion or create an issue with the `question` label.
