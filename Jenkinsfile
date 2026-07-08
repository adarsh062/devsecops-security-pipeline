// =============================================================================
// Enterprise DevSecOps CI/CD Platform — Declarative Jenkins Pipeline
// =============================================================================
//
// Pipeline Stages:
//   1. Clean Workspace      — Remove stale files from previous builds
//   2. Checkout             — Clone the repository
//   3. Gitleaks Secret Scan — Detect secrets before any code execution
//   4. SonarQube Analysis   — SAST: code quality + vulnerability detection
//   5. Quality Gate         — Block pipeline on SonarQube failure
//   6. Install Dependencies — npm install
//   7. Semgrep SAST         — Open-source SAST for security patterns
//   8. Trivy FS Scan        — Scan source code and dependencies for CVEs
//   9. Docker Build & Push  — Build multi-stage image and push to DockerHub
//  10. Trivy Image Scan     — Scan the final Docker image for vulnerabilities
//  11. Deploy to Kubernetes — Apply manifests to EKS cluster
//
// Post: Email notification with scan report attachments (always runs)
// =============================================================================

pipeline {
    agent any

    tools {
        jdk    'jdk17'
        nodejs 'node16'
    }

    environment {
        // -----------------------------------------------------------------------
        // Project Configuration
        // Update these values to match your setup.
        // Store credentials in Jenkins → Manage Jenkins → Credentials.
        // -----------------------------------------------------------------------
        APP_NAME              = 'devsecops-security-pipeline'
        IMAGE_NAME            = 'devsecops-security-pipeline'
        DOCKERHUB_CREDENTIALS = 'dockerhub'           // Jenkins credential ID
        DOCKERHUB_USERNAME    = 'adarsh062'
        SONAR_PROJECT_KEY     = 'devsecops-security-pipeline'
        NOTIFICATION_EMAIL    = 'mauryadarsh9140@gmail.com'

        // SonarQube scanner tool name (configured in Jenkins Global Tool Configuration)
        SCANNER_HOME = tool 'sonar-scanner'
    }

    stages {

        // -----------------------------------------------------------------------
        // Stage 1: Clean Workspace
        // Ensures no stale files from previous builds interfere with this run.
        // -----------------------------------------------------------------------
        stage('Clean Workspace') {
            steps {
                cleanWs()
            }
        }

        // -----------------------------------------------------------------------
        // Stage 2: Checkout from Git
        // Clones the repository. Update the URL to your repository.
        // -----------------------------------------------------------------------
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/adarsh062/devsecops-security-pipeline.git'
            }
        }

        // -----------------------------------------------------------------------
        // Stage 3: Gitleaks — Secret Scanning (Shift-Left Security)
        // Scans the entire git history for accidentally committed secrets:
        // API keys, passwords, tokens, private keys, etc.
        // Runs BEFORE any code execution to catch secrets immediately.
        // -----------------------------------------------------------------------
        stage('Gitleaks Secret Scan') {
            steps {
                sh '''
                    echo "[Gitleaks] Scanning repository for exposed secrets..."
                    gitleaks detect \
                        --source . \
                        --report-format json \
                        --report-path gitleaks-report.json \
                        --exit-code 0    # Set to 1 to BLOCK pipeline on secret detection
                    echo "[Gitleaks] Scan complete. Review gitleaks-report.json for findings."
                '''
            }
        }

        // -----------------------------------------------------------------------
        // Stage 4: SonarQube Analysis
        // Performs static code analysis: code smells, bugs, vulnerabilities,
        // code coverage, and security hotspots.
        // -----------------------------------------------------------------------
        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube-Server') {
                    sh '''
                        $SCANNER_HOME/bin/sonar-scanner \
                          -Dsonar.projectName=${APP_NAME} \
                          -Dsonar.projectKey=${SONAR_PROJECT_KEY} \
                          -Dsonar.sources=src \
                          -Dsonar.exclusions=**/node_modules/**,**/build/**
                    '''
                }
            }
        }

        // -----------------------------------------------------------------------
        // Stage 5: SonarQube Quality Gate
        // Waits for SonarQube to finish analysis and checks if the project
        // meets the defined quality gate criteria.
        // abortPipeline: false — pipeline continues even on gate failure (set
        // to true to enforce the gate as a hard block).
        // -----------------------------------------------------------------------
        stage('Quality Gate') {
            steps {
                script {
                    waitForQualityGate abortPipeline: false, credentialsId: 'SonarQube-Token'
                }
            }
        }

        // -----------------------------------------------------------------------
        // Stage 6: Install Dependencies
        // -----------------------------------------------------------------------
        stage('Install Dependencies') {
            steps {
                sh '''
                    echo "[npm] Installing dependencies..."
                    npm install
                    echo "[npm] Running npm audit for known vulnerabilities..."
                    npm audit --audit-level=high || true  # Report but don't block
                '''
            }
        }

        // -----------------------------------------------------------------------
        // Stage 7: Semgrep SAST
        // Static Application Security Testing using open-source Semgrep rules.
        // Detects: injection flaws, insecure patterns, OWASP Top 10 issues.
        // -----------------------------------------------------------------------
        stage('Semgrep SAST') {
            steps {
                sh '''
                    echo "[Semgrep] Running SAST scan..."
                    semgrep scan \
                        --config=p/default \
                        --config=p/javascript \
                        --config=p/react \
                        --json \
                        --output=semgrep-report.json \
                        src/ || true  # Don't block on findings; review the report
                    echo "[Semgrep] SAST scan complete. Review semgrep-report.json for findings."
                '''
            }
        }

        // -----------------------------------------------------------------------
        // Stage 8: Trivy Filesystem Scan
        // Scans source code and node_modules for known CVEs in dependencies.
        // Reports are attached to the email notification.
        // -----------------------------------------------------------------------
        stage('Trivy Filesystem Scan') {
            steps {
                sh '''
                    echo "[Trivy] Scanning filesystem for vulnerabilities..."
                    trivy fs \
                        --exit-code 0 \
                        --severity HIGH,CRITICAL \
                        --format table \
                        . > trivy-fs-report.txt
                    echo "[Trivy] Filesystem scan complete."
                    cat trivy-fs-report.txt
                '''
            }
        }

        // -----------------------------------------------------------------------
        // Stage 9: Docker Build & Push
        // Builds the multi-stage Docker image and pushes to DockerHub.
        // The image tag uses the Jenkins build number for traceability.
        // -----------------------------------------------------------------------
        stage('Docker Build & Push') {
            steps {
                script {
                    withDockerRegistry(credentialsId: "${DOCKERHUB_CREDENTIALS}", toolName: 'docker') {
                        sh """
                            echo "[Docker] Building image: ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${BUILD_NUMBER}"
                            docker build -t ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${BUILD_NUMBER} .
                            docker tag ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${BUILD_NUMBER} \
                                       ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest
                            echo "[Docker] Pushing image to DockerHub..."
                            docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${BUILD_NUMBER}
                            docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest
                            echo "[Docker] Image pushed successfully."
                        """
                    }
                }
            }
        }

        // -----------------------------------------------------------------------
        // Stage 10: Trivy Image Scan
        // Scans the final Docker image for OS-level and library vulnerabilities.
        // Run AFTER build to catch any vulnerabilities introduced by the image.
        // -----------------------------------------------------------------------
        stage('Trivy Image Scan') {
            steps {
                sh """
                    echo "[Trivy] Scanning Docker image: ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest"
                    trivy image \
                        --exit-code 0 \
                        --severity HIGH,CRITICAL \
                        --format table \
                        ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest > trivy-image-report.txt
                    echo "[Trivy] Image scan complete."
                    cat trivy-image-report.txt
                """
            }
        }

        // -----------------------------------------------------------------------
        // Stage 11: Deploy to Kubernetes (AWS EKS)
        // Applies the Kubernetes manifests to the EKS cluster.
        // The kubeconfig is stored as a Jenkins secret file with ID 'kubernetes'.
        // -----------------------------------------------------------------------
        stage('Deploy to Kubernetes') {
            steps {
                script {
                    dir('k8s') {
                        withKubeConfig(
                            caCertificate: '',
                            clusterName: '',
                            contextName: '',
                            credentialsId: 'kubernetes',
                            namespace: '',
                            restrictKubeConfigAccess: false,
                            serverUrl: ''
                        ) {
                            sh '''
                                echo "[kubectl] Deploying to EKS cluster..."
                                kubectl apply -f deployment.yml
                                kubectl apply -f service.yml
                                echo "[kubectl] Deployment complete."
                                kubectl rollout status deployment/devsecops-security-pipeline --timeout=120s
                            '''
                        }
                    }
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Post Build — Email Notification
    // Always sends a build result email with all scan reports attached.
    // Requires: Email Extension Plugin, SMTP credentials configured in Jenkins.
    // -------------------------------------------------------------------------
    post {
        always {
            emailext(
                attachLog: true,
                subject: "[${currentBuild.result}] ${APP_NAME} — Build #${BUILD_NUMBER}",
                body: """
                    <h2>Build Notification — ${APP_NAME}</h2>
                    <table>
                        <tr><td><b>Status:</b></td>      <td>${currentBuild.result}</td></tr>
                        <tr><td><b>Job:</b></td>         <td>${env.JOB_NAME}</td></tr>
                        <tr><td><b>Build #:</b></td>     <td>${env.BUILD_NUMBER}</td></tr>
                        <tr><td><b>Duration:</b></td>    <td>${currentBuild.durationString}</td></tr>
                        <tr><td><b>Build URL:</b></td>   <td><a href="${env.BUILD_URL}">${env.BUILD_URL}</a></td></tr>
                    </table>
                    <p>Security scan reports are attached. Review any HIGH or CRITICAL findings before the next release.</p>
                """,
                to: "${NOTIFICATION_EMAIL}",
                mimeType: 'text/html',
                attachmentsPattern: 'trivy-fs-report.txt,trivy-image-report.txt,gitleaks-report.json,semgrep-report.json'
            )
        }
        success {
            echo "✅ Pipeline completed successfully. Application deployed to EKS."
        }
        failure {
            echo "❌ Pipeline failed. Check the logs and security scan reports above."
        }
    }
}
