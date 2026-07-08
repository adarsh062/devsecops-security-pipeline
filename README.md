# 🛡️ Enterprise DevSecOps CI/CD Platform

[![CI Pipeline](https://github.com/adarsh062/devsecops-security-pipeline/actions/workflows/ci.yml/badge.svg)](https://github.com/adarsh062/devsecops-security-pipeline/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Docker](https://img.shields.io/badge/Docker-Hub-2496ED?logo=docker&logoColor=white)](https://hub.docker.com/r/adarsh062/devsecops-security-pipeline)
[![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?logo=terraform)](infrastructure/)
[![SonarQube](https://img.shields.io/badge/Code_Quality-SonarQube-4E9BCD?logo=sonarqube)](sonar-project.properties)
[![Security](https://img.shields.io/badge/Security-Gitleaks%20%7C%20Semgrep%20%7C%20Trivy-critical)](SECURITY.md)

---

A production-grade **DevSecOps CI/CD pipeline** demonstrating security-first software delivery practices. This project integrates industry-standard DevSecOps tooling into a fully automated pipeline that scans for secrets, performs static analysis, builds secure Docker images, and deploys to Kubernetes — with full observability through Prometheus and Grafana.

> **Portfolio Project** — Built to demonstrate practical DevSecOps engineering skills for software engineering interviews. Every tool, every stage, and every configuration decision is intentional and explainable.

> **Deployment Note** — This repository includes complete Infrastructure-as-Code and deployment configurations that can be used to provision AWS infrastructure and deploy the application. The Kubernetes (EKS) deployment steps should be executed after configuring AWS credentials and infrastructure. Docker images can be built locally or pushed to DockerHub after configuring Docker credentials.

---

## 📋 Table of Contents

- [Project Overview](#-project-overview)
- [Architecture](#-architecture)
- [Technology Stack](#-technology-stack)
- [CI/CD Pipeline Stages](#-cicd-pipeline-stages)
- [Security Workflow](#-security-workflow)
- [Infrastructure](#-infrastructure)
- [Local Development](#-local-development)
- [Full Deployment Guide](#-full-deployment-guide)
- [Monitoring Setup](#-monitoring-setup)
- [Project Structure](#-project-structure)
- [Learning Outcomes](#-learning-outcomes)
- [Interview Talking Points](#-interview-talking-points)
- [Future Improvements](#-future-improvements)
- [Cleanup](#-cleanup)

---

## 🎯 Project Overview

This platform demonstrates the **DevSecOps lifecycle** — integrating security at every stage of the CI/CD pipeline rather than treating it as an afterthought. The pipeline follows a "shift-left" philosophy: security checks run as early as possible, failing fast when issues are detected.

**What the pipeline does:**
1. Developer pushes code → GitHub webhook triggers Jenkins
2. Gitleaks scans git history for exposed secrets
3. SonarQube analyzes code for quality and security issues
4. Semgrep scans for OWASP Top 10 vulnerabilities
5. Trivy scans the filesystem for dependency CVEs
6. Docker builds a hardened multi-stage image
7. Trivy scans the Docker image for OS-level vulnerabilities
8. Kubernetes (EKS) deploys the application
9. Prometheus + Grafana monitors cluster and application health
10. Email notification delivers scan reports to the team

---

## 🏗️ Architecture

### Full Pipeline Flow

```mermaid
flowchart TD
    DEV([👨‍💻 Developer]) -->|git push| GH[GitHub Repository]

    GH -->|Webhook| JENKINS[Jenkins CI/CD Server\nEC2 t2.large]
    GH -->|GitHub Actions| GA[GitHub Actions\nCI Workflow]

    subgraph SECURITY [" 🔒 Security Gates "]
        GL[Gitleaks\nSecret Scanning]
        SQ[SonarQube\nSAST + Code Quality]
        SM[Semgrep\nOWASP Top 10]
        TFS[Trivy\nFilesystem Scan]
        TIS[Trivy\nImage Scan]
    end

    JENKINS --> GL --> SQ --> SM --> TFS

    subgraph BUILD [" 🐳 Build & Publish "]
        DB[Docker Build\nMulti-Stage]
        DH[(DockerHub\nadarsh062/devsecops-security-pipeline)]
    end

    TFS --> DB --> TIS --> DH

    subgraph DEPLOY [" ☸️ Kubernetes / EKS "]
        EKS[AWS EKS Cluster\n3x t2.small nodes]
        POD1[Pod: devsecops-security-pipeline]
        POD2[Pod: devsecops-security-pipeline]
        LB[AWS Load Balancer]
    end

    DH -->|kubectl apply| EKS
    EKS --> POD1
    EKS --> POD2
    POD1 & POD2 --> LB

    subgraph MONITOR [" 📊 Observability "]
        PROM[Prometheus\nMetrics Collection]
        GRAF[Grafana\nDashboards]
        NE[Node Exporter\nSystem Metrics]
    end

    EKS -->|metrics| PROM
    JENKINS -->|metrics| PROM
    NE -->|system metrics| PROM
    PROM --> GRAF

    JENKINS -->|scan reports| EMAIL[📧 Email\nNotification]

    subgraph IaC [" 🏗️ Infrastructure as Code "]
        TF1[Terraform\njenkins-server]
        TF2[Terraform\nmonitoring-server]
    end

    TF1 --> JENKINS
    TF2 --> PROM

    style SECURITY fill:#1a0a0a,stroke:#f85149,color:#f85149
    style BUILD fill:#0a1a0a,stroke:#3fb950,color:#3fb950
    style DEPLOY fill:#0a0a1a,stroke:#58a6ff,color:#58a6ff
    style MONITOR fill:#1a1a0a,stroke:#d29922,color:#d29922
    style IaC fill:#1a0a1a,stroke:#8b949e,color:#8b949e
```

### AWS Infrastructure Diagram

```mermaid
graph TB
    subgraph AWS ["☁️ AWS Cloud — ap-south-1"]
        subgraph VPC ["🔒 Custom VPC (10.123.0.0/16)"]
            subgraph PUBSUB ["Public Subnet (10.123.1.0/24)"]
                JEC2["Jenkins Server\nt2.large\nJenkins + SonarQube + Docker\nGitleaks + Semgrep + Trivy"]
                MEC2["Monitoring Server\nt2.medium\nPrometheus + Grafana\nNode Exporter"]
            end
            SG1["Security Group\nJenkins: 22,80,443,8080,9000,3000"]
            SG2["Security Group\nMonitoring: 22,80,443,9090,9100,3000"]
        end

        IGW["Internet Gateway"]
        RT["Route Table"]

        subgraph EKS ["AWS EKS Cluster"]
            N1["Worker Node 1\nt2.small"]
            N2["Worker Node 2\nt2.small"]
            N3["Worker Node 3\nt2.small"]
        end

        ALB["Application\nLoad Balancer"]
        S3["S3 Bucket\nTerraform State"]
        IAM["IAM Role\nEC2 Admin Access"]
    end

    IGW --> RT
    RT --> PUBSUB
    JEC2 --- SG1
    MEC2 --- SG2
    EKS --> ALB
    IAM --> JEC2
    JEC2 --> S3

    style JEC2 fill:#161b22,stroke:#238636,color:#f0f6fc
    style MEC2 fill:#161b22,stroke:#d29922,color:#f0f6fc
    style EKS fill:#0d1117,stroke:#58a6ff,color:#f0f6fc
```

---

## 🛠️ Technology Stack

| Category | Tool | Version | Purpose |
|----------|------|---------|---------|
| **CI/CD** | Jenkins | LTS | Primary CI/CD orchestration |
| **CI/CD** | GitHub Actions | — | Parallel CI pipeline, PR security gates |
| **IaC** | Terraform | ~5.0 | AWS infrastructure provisioning |
| **Containerization** | Docker | Latest | Multi-stage image builds |
| **Orchestration** | Kubernetes (EKS) | Latest | Production deployment |
| **Package Manager** | Helm | 3.x | Prometheus stack on EKS |
| **Secret Scanning** | Gitleaks | 8.18.4 | Detect secrets before code execution |
| **SAST** | SonarQube | LTS Community | Code quality + security hotspots |
| **SAST** | Semgrep | Latest | OWASP Top 10, security patterns |
| **Container Security** | Trivy | Latest | CVE scanning: FS + Docker images |
| **Monitoring** | Prometheus | 2.47.1 | Metrics collection and alerting |
| **Visualization** | Grafana | Latest | Dashboards and observability |
| **Application** | React + Node.js | 18 / 20 | Frontend demo application |
| **Web Server** | nginx | Alpine | Production static file serving |

---

## 🔄 CI/CD Pipeline Stages

Both Jenkins and GitHub Actions run equivalent security gates. Jenkins is the primary deployment pipeline; GitHub Actions provides parallel CI for every pull request.

### Jenkins Pipeline (`Jenkinsfile`)

| # | Stage | Tool | What Happens | Output |
|---|-------|------|-------------|--------|
| 1 | Clean Workspace | Jenkins | Remove stale files from prior builds | Clean workspace |
| 2 | Checkout | Git | Clone repository | Source code |
| 3 | Gitleaks Secret Scan | Gitleaks | Scan full git history for secrets | `gitleaks-report.json` |
| 4 | SonarQube Analysis | SonarQube | SAST: bugs, vulnerabilities, code smells | SonarQube dashboard |
| 5 | Quality Gate | SonarQube | Block if quality criteria not met | Pass/Fail |
| 6 | Install Dependencies | npm | Install packages, run `npm audit` | `node_modules/` |
| 7 | Semgrep SAST | Semgrep | OWASP Top 10 + JS security patterns | `semgrep-report.json` |
| 8 | Trivy FS Scan | Trivy | Scan source + dependencies for CVEs | `trivy-fs-report.txt` |
| 9 | Docker Build & Push | Docker | Multi-stage build → push to DockerHub | Tagged image |
| 10 | Trivy Image Scan | Trivy | Scan Docker image for OS-level CVEs | `trivy-image-report.txt` |
| 11 | Deploy to Kubernetes | kubectl | Apply manifests to EKS cluster | Running pods |
| — | Email Notification | Jenkins | Send reports to team (always runs) | Email with attachments |

### GitHub Actions CI (`.github/workflows/ci.yml`)

Runs on every push and PR:

```
secret-scan → sast-scan → code-quality → build-and-scan → docker-scan
  Gitleaks      Semgrep      SonarQube      npm + Trivy FS    Docker + Trivy
```

---

## 🔐 Security Workflow

Security is implemented at **three layers**:

### Layer 1: Code Security (Pre-Build)

```
Developer Commit
    ↓
Gitleaks     → Scans entire git history for secrets, API keys, tokens
SonarQube    → Detects vulnerabilities, SQL injection risks, XSS patterns
Semgrep      → Checks against OWASP Top 10 and JS-specific security rules
npm audit    → Lists known CVEs in npm packages
```

### Layer 2: Container Security (Build)

```
Docker Build (multi-stage)
    ↓
node:20-alpine builder  → Minimal base image, no unnecessary packages
nginx:alpine production → Final image contains only nginx + static files (~25MB)
Trivy FS Scan           → Scans source code and dependency tree for CVEs
Trivy Image Scan        → Scans final Docker image for OS-level vulnerabilities
```

### Layer 3: Infrastructure Security

```
Terraform IAM          → EC2 IAM role, least-privilege principle
Security Groups        → Only required ports open, documented per port
Kubernetes Manifests   → Non-root container user, resource limits, health probes
.gitignore             → Prevents committing .env, tfstate, kubeconfig, scan reports
Gitleaks               → Enforces no-secret policy in every CI run
```

---

## 🏛️ Infrastructure

> This repository includes complete Infrastructure-as-Code configurations. Provision AWS infrastructure by following the [Full Deployment Guide](#-full-deployment-guide) after configuring your AWS credentials.

### Jenkins Server (EC2)
Provisioned by Terraform in `infrastructure/jenkins-server/`:

| Resource | Value |
|----------|-------|
| Instance Type | `t2.large` (minimum — SonarQube requires 4GB RAM) |
| Storage | 30 GB gp3 |
| OS | Ubuntu 22.04 LTS |
| Ports | 22 (SSH), 8080 (Jenkins), 9000 (SonarQube), 3000 (App) |

**Auto-installed by `install_jenkins.sh`:** Jenkins, Docker, SonarQube (container), Trivy, Gitleaks, Semgrep, Terraform, kubectl, eksctl, AWS CLI, Helm

### Monitoring Server (EC2)
Provisioned by Terraform in `infrastructure/monitoring-server/`:

| Resource | Value |
|----------|-------|
| Instance Type | `t2.medium` |
| Storage | 20 GB gp3 |
| Ports | 9090 (Prometheus), 3000 (Grafana), 9100 (Node Exporter) |

**Auto-installed by `install.sh`:** Prometheus 2.47.1, Node Exporter 1.6.1, Grafana

### EKS Cluster (Configuration)

```bash
eksctl create cluster \
  --name devsecops-security-pipeline-cluster \
  --region ap-south-1 \
  --node-type t2.small \
  --nodes 3
```

---

## 💻 Local Development

The fastest way to run this project locally — **no AWS account needed**.

### Prerequisites

- Docker Desktop
- Node.js 20+

### Quick Start (3 Commands)

```bash
# 1. Clone the repository
git clone https://github.com/adarsh062/devsecops-security-pipeline.git
cd devsecops-security-pipeline

# 2. Set up environment variables
cp .env.example .env

# 3. Start the app and SonarQube locally
docker compose up -d
```

**Access services:**
- App: `http://localhost:3000`
- SonarQube: `http://localhost:9000` (admin / admin)

### Run Without Docker

```bash
npm install
npm start
# App runs at http://localhost:3000 with mock data — no API key needed
```

---

## 🚀 Full Deployment Guide

### Phase 1: Provision Infrastructure with Terraform

**Before running:** Create an S3 bucket for Terraform state and update `infrastructure/jenkins-server/backend.tf` with your bucket name.

```bash
# Create S3 bucket for Terraform state (once)
aws s3 mb s3://your-terraform-state-bucket --region ap-south-1

# Jenkins + SonarQube Server
cd infrastructure/jenkins-server

# Review and update variables.tf with your AMI ID and key pair name
terraform init
terraform plan
terraform apply
```

After apply, note the outputs:
```
jenkins_url      = "http://<IP>:8080"
sonarqube_url    = "http://<IP>:9000"
ssh_command      = "ssh -i EC2-key.pem ubuntu@<IP>"
```

```bash
# Monitoring Server
cd infrastructure/monitoring-server
terraform init
terraform apply
```

> ⏱️ The EC2 `user_data` script takes 5–10 minutes to complete all tool installations. Monitor progress:
> ```bash
> ssh -i EC2-key.pem ubuntu@<IP>
> sudo tail -f /var/log/cloud-init-output.log
> ```

---

### Phase 2: Configure Jenkins

**Step 1 — Unlock Jenkins**
```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```
Access Jenkins at `http://<EC2-IP>:8080`, paste the password, install suggested plugins.

**Step 2 — Install Required Plugins**

`Manage Jenkins → Plugins → Available Plugins`:

| Plugin | Purpose |
|--------|---------|
| Eclipse Temurin Installer | JDK 17 auto-install |
| NodeJS | Node.js 16 |
| SonarQube Scanner | SonarQube integration |
| Sonar Quality Gates | Quality gate enforcement |
| Docker / Docker Pipeline | Docker build + push |
| Kubernetes CLI | EKS deployment |
| Email Extension | Scan report notifications |
| Prometheus metrics | Jenkins → Prometheus scraping |

**Step 3 — Configure Global Tools**

`Manage Jenkins → Tools`:
- JDK: Name `jdk17`, install Temurin 17
- NodeJS: Name `node16`, version 16
- SonarQube Scanner: Name `sonar-scanner`
- Docker: Name `docker`

**Step 4 — Add Credentials**

`Manage Jenkins → Credentials → Global → Add Credentials`:

| ID | Type | Value |
|----|------|-------|
| `SonarQube-Token` | Secret text | SonarQube user token |
| `dockerhub` | Username/Password | DockerHub: `adarsh062` + access token |
| `kubernetes` | Secret file | Contents of `~/.kube/config` from EKS |
| `mail` | Username/Password | Gmail address + App Password |

**Step 5 — Configure SonarQube**

1. Access SonarQube at `http://<Jenkins-EC2-IP>:9000` (admin / admin → change password)
2. Generate token: `Administration → Security → Users → Tokens`
3. In Jenkins: `Manage Jenkins → System → SonarQube servers`
   - Name: `SonarQube-Server`
   - URL: `http://<Jenkins-EC2-IP>:9000`
   - Token: select `SonarQube-Token`
4. Create project key: `devsecops-security-pipeline`
5. Create webhook: `SonarQube → Administration → Webhooks → Create`
   - URL: `http://<Jenkins-IP>:8080/sonarqube-webhook/`

**Step 6 — Create the Jenkins Pipeline**

`Jenkins Dashboard → New Item → Pipeline`:
- Name: `devsecops-security-pipeline`
- Pipeline Definition: Pipeline script from SCM
- SCM: Git → `https://github.com/adarsh062/devsecops-security-pipeline.git`
- Script Path: `Jenkinsfile`
- GitHub webhook: `http://<Jenkins-IP>:8080/github-webhook/`

---

### Phase 3: Create EKS Cluster

> Run from the Jenkins EC2 instance — it has kubectl, eksctl, and AWS CLI pre-installed.

```bash
# Attach IAM role to EC2 first (see Terraform outputs for instance ID)
# Then create the EKS cluster (~15 minutes)
eksctl create cluster \
  --name devsecops-security-pipeline-cluster \
  --region ap-south-1 \
  --node-type t2.small \
  --nodes 3

# Verify nodes are ready
kubectl get nodes

# Save kubeconfig as Jenkins credential
cat ~/.kube/config
# Copy content → save as secret.txt → upload to Jenkins as 'kubernetes' secret file
```

The `k8s/deployment.yml` references `adarsh062/devsecops-security-pipeline:latest`. Build and push the image first (or let the Jenkins pipeline handle it on the first run).

---

### Phase 4: Configure Monitoring

**SSH into monitoring server and configure Prometheus:**

```bash
sudo nano /etc/prometheus/prometheus.yml
```

Add these scrape jobs:

```yaml
scrape_configs:
  - job_name: 'node_exporter'
    static_configs:
      - targets: ['<MONITORING-SERVER-IP>:9100']

  - job_name: 'jenkins'
    metrics_path: '/prometheus'
    static_configs:
      - targets: ['<JENKINS-EC2-IP>:8080']
```

```bash
# Validate config
promtool check config /etc/prometheus/prometheus.yml

# Reload Prometheus (no restart needed)
curl -X POST http://localhost:9090/-/reload
```

**Configure Grafana** at `http://<MONITORING-IP>:3000` (admin / admin):

1. Add data source: Prometheus → URL: `http://localhost:9090`
2. Import dashboards:

| Dashboard | ID | Shows |
|-----------|----|-------|
| Node Exporter Full | `1860` | CPU, memory, disk, network |
| Jenkins Performance | `9964` | Build metrics, job durations |
| Kubernetes Pods | `15760` | Pod health, restarts, resources |
| EKS Cluster | `17119` | Cluster-level metrics |

---

## 📊 Monitoring Setup

### Prometheus on EKS (Helm)

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

kubectl create namespace prometheus

helm install prometheus-stack \
  prometheus-community/kube-prometheus-stack \
  -n prometheus

# Expose Prometheus via LoadBalancer
kubectl edit svc prometheus-stack-kube-prometheus-prometheus -n prometheus
# Change type: ClusterIP → LoadBalancer

kubectl get svc -n prometheus
```

Add as Grafana data source: `Prometheus-EKS → http://<LoadBalancer>:9090`

Import EKS dashboard `15760` and `17119` with `Prometheus-EKS` data source.

---

## 📁 Project Structure

```
devsecops-security-pipeline/
│
├── 📄 Jenkinsfile                    # Declarative CI/CD pipeline (11 stages)
├── 📄 Dockerfile                     # Multi-stage: node:20-alpine → nginx:alpine
├── 📄 docker-compose.yml             # Local development (app + SonarQube)
├── 📄 sonar-project.properties       # SonarQube project configuration
├── 📄 .gitleaks.toml                 # Gitleaks secret scanning rules + allowlist
├── 📄 .env.example                   # Environment variable template
├── 📄 SECURITY.md                    # Security policy and disclosure process
├── 📄 CONTRIBUTING.md                # Contribution guidelines
├── 📄 CHANGELOG.md                   # Project change history
│
├── 📁 .github/
│   └── 📁 workflows/
│       └── 📄 ci.yml                 # GitHub Actions CI (5 security jobs)
│
├── 📁 infrastructure/
│   ├── 📁 jenkins-server/            # Jenkins + SonarQube EC2
│   │   ├── main.tf                   # VPC, EC2, IAM, Security Groups
│   │   ├── variables.tf              # Configurable input variables
│   │   ├── outputs.tf                # Jenkins URL, SSH command, SonarQube URL
│   │   ├── provider.tf               # AWS provider (ap-south-1)
│   │   ├── backend.tf                # S3 remote state backend
│   │   └── install_jenkins.sh        # Bootstrap: all DevSecOps tools
│   │
│   └── 📁 monitoring-server/         # Prometheus + Grafana EC2
│       ├── main.tf                   # EC2, Security Group
│       ├── variables.tf              # Configurable input variables
│       ├── outputs.tf                # Prometheus URL, Grafana URL
│       ├── provider.tf               # AWS provider
│       └── install.sh                # Bootstrap: Prometheus + Grafana + Node Exporter
│
├── 📁 k8s/
│   ├── deployment.yml                # 2 replicas, resource limits, health probes, non-root
│   └── service.yml                   # LoadBalancer + Prometheus annotations
│
├── 📁 src/                           # React application source
│   ├── App.js                        # Root component, routing
│   ├── index.css                     # Global styles
│   ├── 📁 components/                # UI components (feed, cards, search, navbar)
│   └── 📁 utils/
│       ├── constants.js              # DevSecOps sidebar categories + demo data
│       └── fetchFromAPI.js           # Mock API layer (works offline for demos)
│
└── 📁 public/
    └── index.html                    # HTML entry point
```

---

## 🎓 Learning Outcomes

By building and understanding this project, you demonstrate practical experience with:

**DevSecOps & Shift-Left Security**
- Running security gates before deployment — Gitleaks, SonarQube, Semgrep, Trivy
- Understanding the difference between SAST, secret scanning, and container scanning
- Configuring quality gates that can block the pipeline on security failures

**CI/CD Engineering**
- Writing declarative Jenkins pipelines from scratch with proper environment variable management
- Designing multi-job GitHub Actions workflows with dependency chains (`needs:`)
- Using build number tagging for Docker image traceability (`image:42` not just `latest`)
- Post-build actions — attaching security scan reports to email notifications

**Infrastructure as Code (Terraform)**
- Extracting hardcoded values into `variables.tf` for reusability
- Using `outputs.tf` to surface useful values after `terraform apply`
- Remote state management with S3 backend
- EC2 `user_data` bootstrapping for automated tool installation

**Containerization Best Practices**
- Multi-stage Docker builds: `node:20-alpine` builder → `nginx:alpine` production
- Why multi-stage matters: ~25MB image vs. ~1GB; no dev tools in production
- Docker Compose for local development without cloud dependencies
- Health checks for Kubernetes liveness/readiness integration

**Kubernetes**
- EKS cluster provisioning with `eksctl`
- Writing deployment manifests with resource limits, security context, and health probes
- Service configuration with LoadBalancer type and Prometheus scrape annotations
- Helm for installing the Prometheus monitoring stack on EKS

**Observability**
- Prometheus scrape configuration for multiple targets (Jenkins, Node Exporter, EKS)
- Grafana data source configuration and dashboard import
- Understanding the metrics pipeline: application → exporter → Prometheus → Grafana

---

## 💬 Interview Talking Points

Common DevSecOps interview questions this project prepares you to answer:

**1. "What is shift-left security, and how have you implemented it?"**
> Shift-left means moving security earlier in the development process. In this pipeline, Gitleaks runs before any code execution to detect secrets, SonarQube and Semgrep analyze source code before build, and Trivy scans dependencies before the Docker image is pushed. Security is a gate, not an afterthought.

**2. "What's the difference between your Jenkins pipeline and GitHub Actions? Why both?"**
> Jenkins is the primary deployment pipeline — it has full access to the EKS cluster and handles the complete lifecycle from scan to deploy. GitHub Actions is a developer-facing CI gate on every PR, running security checks without requiring Jenkins credentials. The combination means code is checked twice: once when submitted, once when deployed.

**3. "Why use a multi-stage Dockerfile?"**
> Single-stage builds ship development dependencies, build tools, and source code into the production image. Multi-stage builds use a Node.js image only for compiling, then copy only the built static files into an nginx:alpine image. The result is a ~25MB image instead of ~1GB, with a dramatically smaller attack surface for vulnerability scanners.

**4. "What does Trivy actually scan, and when does each scan run?"**
> Trivy runs twice. The filesystem scan (`trivy fs .`) runs before Docker build and checks source code and `node_modules` against the CVE database. The image scan (`trivy image`) runs after build and checks the final Docker image for OS-level vulnerabilities (Alpine packages, nginx) that weren't visible in the source scan.

**5. "How is the infrastructure secured?"**
> Three layers: network (Security Groups restrict inbound to documented ports only), identity (EC2 IAM role instead of hardcoded AWS credentials), and secrets management (.gitignore prevents committing .env, terraform state, and kubeconfig; Gitleaks enforces this in CI on every push).

**6. "What would you add next to improve this pipeline?"**
> Practical next steps: (1) Argo CD for GitOps-style deployments with automatic rollback, (2) OPA/Gatekeeper for Kubernetes policy-as-code, (3) AWS WAF in front of the Load Balancer, (4) Dependabot for automated dependency update PRs, (5) Slack notifications alongside email.

---

## 🔭 Future Improvements

| Enhancement | Why It Matters |
|-------------|----------------|
| **Argo CD** | GitOps continuous delivery with automatic rollback on failure |
| **OPA Gatekeeper** | Enforce Kubernetes security policies as code before pod scheduling |
| **AWS WAF** | Web Application Firewall in front of the EKS Load Balancer |
| **Dependabot** | Automated PRs for dependency security updates |
| **Multi-environment** | Separate dev/staging/prod with pipeline promotion gates |
| **Slack Notifications** | Real-time pipeline alerts in team channels |
| **Terraform Modules** | Reusable modules for VPC, EKS, and EC2 provisioning patterns |
| **AWS Secrets Manager** | Replace Jenkins credential store with centralized secrets management |

---

## 🧹 Cleanup

Remove all AWS resources to avoid unexpected charges:

```bash
# 1. Delete Kubernetes application
kubectl delete -f k8s/deployment.yml
kubectl delete -f k8s/service.yml

# 2. Remove Prometheus from EKS
kubectl delete namespace prometheus

# 3. Delete the EKS cluster (~15 minutes)
eksctl delete cluster \
  --name devsecops-security-pipeline-cluster \
  --region ap-south-1

# 4. Destroy Jenkins server
cd infrastructure/jenkins-server
terraform destroy -auto-approve

# 5. Destroy monitoring server
cd ../monitoring-server
terraform destroy -auto-approve
```

> ⚠️ **Cost Reminder** — The default setup uses `t2.large` + `t2.medium` EC2 instances and a 3-node EKS cluster. Always run `terraform destroy` after you're done to avoid unexpected charges.

---

## 📄 License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

---

## 🙏 Acknowledgments

Built as an original portfolio project demonstrating DevSecOps engineering practices.

**Tools:** Jenkins · GitHub Actions · Terraform · Docker · Kubernetes · SonarQube · Semgrep · Gitleaks · Trivy · Prometheus · Grafana · AWS EKS · React · nginx

---

<div align="center">

**⭐ Star this repo if you found it helpful for your DevSecOps learning journey**

[🐛 Report a Bug](https://github.com/adarsh062/devsecops-security-pipeline/issues) · [💡 Request a Feature](https://github.com/adarsh062/devsecops-security-pipeline/discussions) · [🔒 Report a Vulnerability](SECURITY.md)

</div>
