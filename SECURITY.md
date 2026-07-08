# Security Policy

## Overview

This document describes the security posture of the **Enterprise DevSecOps CI/CD Platform** and how to report vulnerabilities responsibly.

Security is built into every stage of this pipeline — from secret scanning before code execution to container scanning before deployment. This project is designed as a practical example of DevSecOps principles and shift-left security.

---

## Supported Versions

| Version | Supported |
|---------|-----------|
| `main` branch | ✅ Active |
| Feature branches | ⚠️ Development only |

---

## Security Controls in This Project

| Stage | Tool | What It Detects |
|-------|------|-----------------|
| Pre-build | Gitleaks | Secrets, API keys, tokens in code and git history |
| Static Analysis | SonarQube | Code vulnerabilities, security hotspots, code smells |
| SAST | Semgrep | OWASP Top 10 patterns, injection flaws, insecure code |
| Dependency Scan | npm audit | Known CVEs in npm packages |
| Filesystem Scan | Trivy | CVEs in source dependencies and build artifacts |
| Container Scan | Trivy | OS-level and library CVEs in Docker images |
| IaC | Terraform | Least-privilege IAM, security group configuration |
| Kubernetes | K8s manifests | Non-root containers, resource limits, health probes |

---

## Reporting a Vulnerability

If you discover a security vulnerability in this project:

1. **Do not open a public GitHub issue** for security vulnerabilities.
2. **Email the maintainer** at: `mauryadarsh9140@gmail.com`
3. Include the following in your report:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested remediation (if known)

You will receive a response within **72 hours**.

---

## Scope

**In scope:**
- Jenkinsfile pipeline logic
- GitHub Actions workflow configuration
- Docker image security
- Kubernetes manifest security
- Terraform IAM and security group configuration
- Application source code in `src/`

**Out of scope:**
- Third-party dependencies (report these to the upstream maintainer)
- AWS infrastructure issues beyond this project's Terraform scope
- Social engineering attacks

---

## Security Best Practices for Contributors

Before submitting a pull request:

- Run `gitleaks detect --source . --exit-code 1` locally to check for secrets
- Run `npm audit` and address HIGH/CRITICAL vulnerabilities
- Run `semgrep scan --config=p/default src/` and review findings
- Do not hardcode credentials, API keys, or tokens in any file
- Use `.env.example` for documenting required variables (never `.env`)

---

## Disclosure Policy

This project follows **responsible disclosure**. Once a vulnerability is confirmed:

1. A fix will be developed and tested
2. The fix will be committed to `main`
3. A security advisory will be added to the repository
4. Credit will be given to the reporter (unless anonymity is requested)
