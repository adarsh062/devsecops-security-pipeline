# Changelog

All notable changes to the **Enterprise DevSecOps CI/CD Platform** are documented here.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## [1.0.0] — 2026-07-08

### 🚀 Initial Release — Original Portfolio Project

This release represents a complete transformation from a cloned YouTube video player DevSecOps tutorial into an original, production-quality portfolio project demonstrating enterprise DevSecOps engineering practices.

---

### Added

#### CI/CD Pipeline
- **`Jenkinsfile`** — Created from scratch. Full 11-stage declarative Jenkins pipeline:
  - Clean Workspace, Checkout, Gitleaks Secret Scan, SonarQube Analysis, Quality Gate, Install Dependencies, Semgrep SAST, Trivy Filesystem Scan, Docker Build & Push, Trivy Image Scan, Deploy to Kubernetes
  - All configurable values extracted into `environment {}` block (no hardcoded secrets)
  - Docker images tagged with Jenkins `BUILD_NUMBER` for traceability
  - HTML email notification with all scan reports attached (runs on every build)

#### GitHub Actions
- **`.github/workflows/ci.yml`** — New GitHub Actions CI pipeline with 5 sequential jobs:
  - `secret-scan`: Gitleaks via `gitleaks/gitleaks-action@v2`
  - `sast-scan`: Semgrep with `p/default`, `p/javascript`, `p/react`, `p/owasp-top-ten`
  - `code-quality`: SonarQube via `SonarSource/sonarqube-scan-action`
  - `build-and-scan`: React build + npm audit + Trivy filesystem scan
  - `docker-scan`: Docker build + Trivy image scan + conditional DockerHub push (main branch only)

#### Security Tooling
- **`.gitleaks.toml`** — Gitleaks configuration with custom rules for AWS keys, SonarQube tokens, DockerHub tokens; allowlist for known safe documentation values
- **`sonar-project.properties`** — SonarQube project config file (projectKey, sources, exclusions, test paths)
- **`SECURITY.md`** — Security policy including supported versions, security controls table, responsible disclosure process, and contributor security requirements

#### Docker & Local Development
- **`docker-compose.yml`** — Local development environment: React app with hot-reload + SonarQube LTS with persistent volumes; no AWS dependencies
- **`Dockerfile`** — Rewritten as multi-stage build:
  - Stage 1 (builder): `node:20-alpine` — dependency install + React production build
  - Stage 2 (production): `nginx:alpine` — serves only compiled static files (~25MB vs ~1GB)
  - Added `HEALTHCHECK` for Kubernetes probe compatibility
  - Uses `npm ci` instead of `npm install` for reproducible builds

#### Infrastructure (Terraform)
- **`infrastructure/jenkins-server/variables.tf`** — New: extracted all hardcoded values (`aws_region`, `instance_type`, `ami_id`, `key_name`, `project_name`, `volume_size`, `vpc_cidr`, `subnet_cidr`, `availability_zone`)
- **`infrastructure/jenkins-server/outputs.tf`** — New: `jenkins_public_ip`, `jenkins_url`, `sonarqube_url`, `instance_id`, `ssh_command`
- **`infrastructure/monitoring-server/variables.tf`** — New: equivalent variables for monitoring server
- **`infrastructure/monitoring-server/outputs.tf`** — New: `monitoring_server_ip`, `prometheus_url`, `grafana_url`, `ssh_command`

#### Documentation
- **`CONTRIBUTING.md`** — Contribution guidelines: local setup, dev workflow, security requirements for PRs, commit message convention, PR checklist
- **`CHANGELOG.md`** — This file

---

### Changed

#### Project Structure (Folder Renames)
- `jenkins_terraform/` → `infrastructure/jenkins-server/` — clearer hierarchy, consistent naming
- `monitoring-server/` → `infrastructure/monitoring-server/` — grouped under `infrastructure/`
- `Kubernetes/` → `k8s/` — lowercase, industry-standard shorthand

#### Infrastructure (Terraform)
- **`infrastructure/jenkins-server/main.tf`**
  - Renamed `example_role` → `devsecops_jenkins_role`
  - Renamed `example_profile` → `devsecops_jenkins_profile`
  - Renamed `example_attachment` → `devsecops_jenkins_policy_attachment`
  - Renamed `project_vpc` → `devsecops_vpc` and all related resources with consistent naming
  - Updated EC2 instance tag from `Jenkins-ARGO` → `${var.project_name}-jenkins-server`
  - All hardcoded values replaced with `var.*` references
  - Added `Project`, `Environment`, `ManagedBy = "Terraform"` tags to all resources
  - Security group description now documents purpose of each port
  - Storage type updated from default to `gp3`

- **`infrastructure/jenkins-server/backend.tf`**
  - Changed bucket placeholder from `dhruv-darji123` → `your-terraform-state-bucket`
  - Added comment: "Replace this bucket with your own S3 backend bucket before running terraform init"
  - Updated state key from `Jenkins/terraform.tfstate` → `jenkins-server/terraform.tfstate`

- **`infrastructure/jenkins-server/provider.tf`**
  - Region now uses `var.aws_region` instead of hardcoded `"ap-south-1"`

- **`infrastructure/jenkins-server/install_jenkins.sh`**
  - Added `set -euo pipefail` — script now fails fast on any error
  - Added `log()` function with timestamps for all installation steps
  - Added **Gitleaks 8.18.4** installation
  - Added **Semgrep** installation via pip3
  - Added final verification block logging all installed tool versions
  - Improved comments and section headers throughout
  - SonarQube container now starts with `--restart=unless-stopped`

- **`infrastructure/monitoring-server/main.tf`**
  - Resource names updated with `var.project_name` prefix
  - Added `Project`, `Environment`, `ManagedBy` tags
  - Security group description updated with per-port documentation
  - Storage type updated to `gp3`

- **`infrastructure/monitoring-server/provider.tf`**
  - Region now uses `var.aws_region`

#### Kubernetes
- **`k8s/deployment.yml`** (was `Kubernetes/deployment.yml`)
  - Renamed `youtube-app` → `devsecops-security-pipeline`
  - Updated Docker image from `dhruvdarji123/youtube:latest` → `adarsh062/devsecops-security-pipeline:latest`
  - Added `resources.requests` and `resources.limits` (CPU: 100m–500m, Memory: 128Mi–256Mi)
  - Added `readinessProbe` — Kubernetes waits until app is ready before routing traffic
  - Added `livenessProbe` — Kubernetes restarts container if it becomes unresponsive
  - Added `securityContext` — `runAsNonRoot: true`, `runAsUser: 101` (nginx user)
  - Added version and environment labels

- **`k8s/service.yml`** (was `Kubernetes/service.yml`)
  - Renamed `youtube-app` → `devsecops-security-pipeline-service`
  - Added `prometheus.io/scrape: "true"` and `prometheus.io/port: "80"` annotations
  - Added explicit `protocol: TCP` and `name: http` on port definition

#### React Application
- **`src/utils/constants.js`**
  - Removed YouTube logo URL (external dependency)
  - Replaced YouTube sidebar categories (Music, Gaming, Fashion...) with DevSecOps categories: Dashboard, CI/CD Pipelines, Security Scans, SAST, Container Scans, Infrastructure, Kubernetes, Monitoring, Code Quality, Build Artifacts, Compliance, Reports, Settings
  - Updated icons from YouTube-specific to DevSecOps-relevant MUI icons
  - Updated demo data to DevSecOps-themed placeholder content
  - Replaced YouTube thumbnail URLs with `placehold.co` placeholders

- **`src/utils/fetchFromAPI.js`**
  - Removed YouTube RapidAPI base URL and API key dependency
  - Added `USE_MOCK_DATA` flag — app works offline for demos with no API key required
  - Added mock data layer with 6 DevSecOps-themed pipeline cards (Jenkins, GitHub Actions, Terraform, SonarQube, Trivy, Grafana)
  - Added proper error handling with `try/catch` and meaningful error messages
  - Added `axios` instance with timeout configuration

- **`src/components/Navbar.jsx`**
  - Removed external logo image from `https://i.ibb.co/s9Qys2j/logo.png`
  - Added inline SVG shield icon (no external image dependency)
  - Updated branding text: **DevSecOps Platform** with `#58a6ff` accent
  - Dark GitHub-style theme: `#0d1117` background, `#21262d` border

- **`src/components/Sidebar.jsx`**
  - Active category color: red (`#FC1503`) → GitHub green (`#238636`)
  - Icon accent color: blue → `#58a6ff`

- **`src/components/Feed.jsx`**
  - Default category: `"New"` → `"Dashboard"`
  - Label: `"videos"` → `"Pipeline"` (with `#58a6ff` accent)
  - Copyright text: `"JSM Media"` → `"Enterprise DevSecOps Platform"`
  - Sidebar border color updated to `#21262d`

- **`src/components/VideoDetail.jsx`**
  - Removed hardcoded `youtube.com/watch?v=` URL
  - ReactPlayer now uses generic URL with Vimeo fallback

- **`public/index.html`**
  - Title: `React App` → `Enterprise DevSecOps Platform`
  - Meta description updated to describe the DevSecOps platform
  - `theme-color` updated to `#0d1117` (dark GitHub theme)

- **`package.json`**
  - `name`: `project_youtube_video_player` → `devsecops-security-pipeline`

#### Configuration Files
- **`.env.example`** — Expanded from 1 line to full configuration template covering app, Docker, SonarQube, AWS, and notifications
- **`.gitignore`** — Added: Terraform state files (`*.tfstate`, `.terraform/`), security scan outputs (`trivy*.txt`, `*.sarif`, `gitleaks-report.json`), Kubernetes secrets (`secret.txt`, `kubeconfig`)
- **`.dockerignore`** — Expanded to exclude `infrastructure/`, `k8s/`, `.github/`, documentation, and security scan outputs from Docker build context

#### README.md
- Complete rewrite — removed all original tutorial content
- Added: Mermaid architecture diagrams (pipeline flow + AWS infrastructure)
- Added: Technology stack table with versions and purposes
- Added: CI/CD pipeline stages table (11 Jenkins stages + GitHub Actions jobs)
- Added: Security workflow explanation (3 layers: code, container, infrastructure)
- Added: Full deployment guide (4 phases: Terraform → Jenkins → EKS → Monitoring)
- Added: Project structure directory tree with explanations
- Added: Learning outcomes section
- Added: Interview talking points with sample answers
- Added: Future improvements roadmap
- Added: Cleanup commands

---

### Removed

- **`jenkins_terraform/`** — Replaced by `infrastructure/jenkins-server/` (all files migrated + improved)
- **`monitoring-server/`** — Replaced by `infrastructure/monitoring-server/` (all files migrated + improved)
- **`Kubernetes/`** — Replaced by `k8s/` (all files migrated + improved)
- YouTube API key build arg from Dockerfile (`--build-arg REACT_APP_RAPID_API_KEY=...`)
- All references to `dhruvdarji123`, `darjidhruv26`, `YouTube-DevSecOps`, `youtube-cluster`, `youtube-service`
- External logo image dependency on `i.ibb.co`
- Hardcoded API key in original README pipeline snippets

---

### Fixed
- Jenkins EC2 instance was tagged `Jenkins-ARGO` (incorrect) → `enterprise-devsecops-jenkins-server`
- Terraform IAM resources had generic names (`example_role`, `example_profile`) → descriptive names
- SonarQube project was named `Youtube-CICD` → `devsecops-security-pipeline`
- Docker base image `node:16` (EOL) → `node:20-alpine` (LTS)
- Single-stage Dockerfile (shipped dev dependencies to production) → multi-stage build
- `npm install` in Dockerfile → `npm ci` for reproducible, locked installs
- Missing `Jenkinsfile` — pipeline only existed as README code snippets

---

### Security
- Removed hardcoded RapidAPI key from original README pipeline code blocks
- Removed hardcoded DockerHub credentials (`dhruvdarji123/youtube:latest`) from all pipeline references
- Removed hardcoded email address from original pipeline post block
- Added `set -euo pipefail` to install scripts — prevents silent failures during bootstrapping
- Added non-root user configuration to Kubernetes deployment (`runAsUser: 101`)
- Added resource limits to prevent noisy-neighbor issues in shared clusters
