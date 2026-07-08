#!/bin/bash
# =============================================================================
# Enterprise DevSecOps CI/CD Platform — Jenkins Server Bootstrap Script
# =============================================================================
# This script runs automatically on first boot when Terraform provisions the
# EC2 instance. It installs and configures all DevSecOps tooling required for
# the CI/CD pipeline.
#
# Tools installed:
#   - Temurin JDK 17 (required for Jenkins)
#   - Jenkins LTS
#   - Docker + SonarQube (runs as Docker container)
#   - Trivy (container & filesystem vulnerability scanner)
#   - Gitleaks (secret scanning)
#   - Semgrep (SAST — static application security testing)
#   - Terraform
#   - kubectl + eksctl (Kubernetes / EKS management)
#   - AWS CLI v2
#   - Helm (Kubernetes package manager)
# =============================================================================

set -euo pipefail  # Exit on error, undefined variables, and pipe failures

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

log "======================================================"
log "Starting Enterprise DevSecOps Platform Bootstrap"
log "======================================================"

# ------------------------------------------------------------------------------
# System Update
# ------------------------------------------------------------------------------
log "Updating system packages..."
sudo apt update -y

# ------------------------------------------------------------------------------
# Install Temurin JDK 17 (required for Jenkins)
# ------------------------------------------------------------------------------
log "Installing Temurin JDK 17..."
wget -O - https://packages.adoptium.net/artifactory/api/gpg/key/public | tee /etc/apt/keyrings/adoptium.asc
echo "deb [signed-by=/etc/apt/keyrings/adoptium.asc] https://packages.adoptium.net/artifactory/deb $(awk -F= '/^VERSION_CODENAME/{print$2}' /etc/os-release) main" | tee /etc/apt/sources.list.d/adoptium.list
sudo apt update -y
sudo apt install temurin-17-jdk -y
log "JDK version: $(/usr/bin/java --version 2>&1 | head -1)"

# ------------------------------------------------------------------------------
# Install Jenkins LTS
# ------------------------------------------------------------------------------
log "Installing Jenkins LTS..."
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null
echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/ | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt-get update -y
sudo apt-get install jenkins -y
sudo systemctl start jenkins
sudo systemctl enable jenkins
log "Jenkins installed and started."

# ------------------------------------------------------------------------------
# Install Docker + Start SonarQube container
# ------------------------------------------------------------------------------
log "Installing Docker..."
sudo apt-get install docker.io -y
sudo usermod -aG docker ubuntu
sudo usermod -aG docker jenkins
newgrp docker
sudo chmod 777 /var/run/docker.sock

log "Starting SonarQube container (port 9000)..."
docker run -d \
  --name sonarqube \
  --restart=unless-stopped \
  -p 9000:9000 \
  sonarqube:lts-community
log "SonarQube is starting. Access at http://<EC2-IP>:9000 (may take ~60 seconds)"

# ------------------------------------------------------------------------------
# Install Trivy — Container & Filesystem Vulnerability Scanner
# ------------------------------------------------------------------------------
log "Installing Trivy..."
sudo apt-get install wget apt-transport-https gnupg lsb-release -y
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" | sudo tee -a /etc/apt/sources.list.d/trivy.list
sudo apt-get update
sudo apt-get install trivy -y
log "Trivy version: $(trivy --version)"

# ------------------------------------------------------------------------------
# Install Gitleaks — Secret Scanning (shift-left security)
# ------------------------------------------------------------------------------
log "Installing Gitleaks..."
GITLEAKS_VERSION="8.18.4"
wget -q "https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_linux_x64.tar.gz" -O /tmp/gitleaks.tar.gz
tar -xzf /tmp/gitleaks.tar.gz -C /tmp gitleaks
sudo mv /tmp/gitleaks /usr/local/bin/gitleaks
sudo chmod +x /usr/local/bin/gitleaks
rm -f /tmp/gitleaks.tar.gz
log "Gitleaks version: $(gitleaks version)"

# ------------------------------------------------------------------------------
# Install Semgrep — SAST (Static Application Security Testing)
# ------------------------------------------------------------------------------
log "Installing Semgrep..."
sudo apt-get install python3-pip -y
python3 -m pip install semgrep --quiet
log "Semgrep version: $(semgrep --version)"

# ------------------------------------------------------------------------------
# Install Terraform
# ------------------------------------------------------------------------------
log "Installing Terraform..."
sudo apt install wget -y
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform -y
log "Terraform version: $(terraform version)"

# ------------------------------------------------------------------------------
# Install kubectl
# ------------------------------------------------------------------------------
log "Installing kubectl..."
sudo apt update
sudo apt install curl -y
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm -f kubectl
log "kubectl version: $(kubectl version --client --short 2>/dev/null || kubectl version --client)"

# ------------------------------------------------------------------------------
# Install AWS CLI v2
# ------------------------------------------------------------------------------
log "Installing AWS CLI v2..."
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "/tmp/awscliv2.zip"
sudo apt-get install unzip -y
unzip -q /tmp/awscliv2.zip -d /tmp
sudo /tmp/aws/install
rm -rf /tmp/awscliv2.zip /tmp/aws
log "AWS CLI version: $(aws --version)"

# ------------------------------------------------------------------------------
# Install eksctl — EKS cluster management CLI
# ------------------------------------------------------------------------------
log "Installing eksctl..."
curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp
sudo mv /tmp/eksctl /usr/local/bin/eksctl
log "eksctl version: $(eksctl version)"

# ------------------------------------------------------------------------------
# Install Helm — Kubernetes package manager (used for Prometheus stack)
# ------------------------------------------------------------------------------
log "Installing Helm..."
curl -fsSL -o /tmp/get_helm.sh https://raw.githubusercontent.com/helm/helm/master/scripts/get-helm-3
chmod 700 /tmp/get_helm.sh
/tmp/get_helm.sh
rm -f /tmp/get_helm.sh
log "Helm version: $(helm version --short)"

# ------------------------------------------------------------------------------
# Final Verification
# ------------------------------------------------------------------------------
log "======================================================"
log "Bootstrap complete! Tool versions:"
log "  Java:      $(/usr/bin/java --version 2>&1 | head -1)"
log "  Jenkins:   $(jenkins --version 2>/dev/null || echo 'check systemctl status jenkins')"
log "  Docker:    $(docker --version)"
log "  Trivy:     $(trivy --version)"
log "  Gitleaks:  $(gitleaks version)"
log "  Semgrep:   $(semgrep --version)"
log "  Terraform: $(terraform version -json | python3 -c 'import sys,json; print(json.load(sys.stdin)[\"terraform_version\"])')"
log "  kubectl:   $(kubectl version --client --short 2>/dev/null | head -1)"
log "  AWS CLI:   $(aws --version)"
log "  eksctl:    $(eksctl version)"
log "  Helm:      $(helm version --short)"
log "======================================================"
log "Jenkins: http://<EC2-IP>:8080"
log "SonarQube: http://<EC2-IP>:9000"
log "======================================================"
