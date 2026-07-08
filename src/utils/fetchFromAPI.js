import axios from 'axios';

// ---------------------------------------------------------------------------
// API Configuration
// ---------------------------------------------------------------------------
// Set REACT_APP_API_BASE_URL in your .env file to point to a real backend.
// When REACT_APP_USE_MOCK_DATA=true (or no API URL is set), the app returns
// placeholder data so it works offline for demos and local development.
// ---------------------------------------------------------------------------

export const BASE_URL = process.env.REACT_APP_API_BASE_URL || 'https://api.example.com/v1';

const USE_MOCK_DATA =
  process.env.REACT_APP_USE_MOCK_DATA === 'true' || !process.env.REACT_APP_API_BASE_URL;

const apiClient = axios.create({
  baseURL: BASE_URL,
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// ---------------------------------------------------------------------------
// fetchFromAPI — Primary data fetching utility
// Returns mock data when no real API is configured (local dev / demo mode).
// ---------------------------------------------------------------------------
export const fetchFromAPI = async (url) => {
  if (USE_MOCK_DATA) {
    return getMockData(url);
  }

  try {
    const { data } = await apiClient.get(`/${url}`);
    return data;
  } catch (error) {
    console.error(`[API Error] Failed to fetch /${url}:`, error.message);
    throw error;
  }
};

// ---------------------------------------------------------------------------
// getMockData — Returns realistic placeholder data for local development.
// Simulates a DevSecOps dashboard API response.
// ---------------------------------------------------------------------------
const getMockData = (url) => {
  const mockPipelines = {
    kind: 'pipelineListResponse',
    items: [
      {
        id: { pipelineId: 'pl-001' },
        snippet: {
          title: 'Enterprise CI/CD — Full Pipeline Run',
          description: 'Jenkins pipeline: Gitleaks → SonarQube → Semgrep → Trivy → Docker Build → EKS Deploy',
          thumbnails: { medium: { url: 'https://placehold.co/320x180/0d1117/58a6ff?text=Jenkins+Pipeline' } },
          channelId: 'devsecops-team',
          channelTitle: 'DevSecOps Engineering',
        },
        statistics: { viewCount: '1240', likeCount: '98' },
      },
      {
        id: { pipelineId: 'pl-002' },
        snippet: {
          title: 'GitHub Actions — Security Gate Workflow',
          description: 'Automated security scanning: Gitleaks secret detection + Semgrep SAST + Trivy container scan',
          thumbnails: { medium: { url: 'https://placehold.co/320x180/0d1117/3fb950?text=GitHub+Actions' } },
          channelId: 'devsecops-team',
          channelTitle: 'DevSecOps Engineering',
        },
        statistics: { viewCount: '870', likeCount: '62' },
      },
      {
        id: { pipelineId: 'pl-003' },
        snippet: {
          title: 'Terraform — AWS EKS Cluster Provisioning',
          description: 'Infrastructure as Code: VPC, EC2, EKS cluster, IAM roles, security groups provisioned with Terraform',
          thumbnails: { medium: { url: 'https://placehold.co/320x180/0d1117/8b949e?text=Terraform+IaC' } },
          channelId: 'infrastructure-team',
          channelTitle: 'Infrastructure as Code',
        },
        statistics: { viewCount: '560', likeCount: '41' },
      },
      {
        id: { pipelineId: 'pl-004' },
        snippet: {
          title: 'SonarQube — Code Quality Analysis Report',
          description: 'Static analysis results: code smells, vulnerabilities, coverage, and maintainability metrics',
          thumbnails: { medium: { url: 'https://placehold.co/320x180/0d1117/d29922?text=SonarQube+SAST' } },
          channelId: 'security-team',
          channelTitle: 'Application Security',
        },
        statistics: { viewCount: '430', likeCount: '35' },
      },
      {
        id: { pipelineId: 'pl-005' },
        snippet: {
          title: 'Trivy — Container Vulnerability Scan',
          description: 'Docker image scan results: CVE detection, severity levels, and remediation steps',
          thumbnails: { medium: { url: 'https://placehold.co/320x180/0d1117/f85149?text=Trivy+Scan' } },
          channelId: 'security-team',
          channelTitle: 'Application Security',
        },
        statistics: { viewCount: '380', likeCount: '29' },
      },
      {
        id: { pipelineId: 'pl-006' },
        snippet: {
          title: 'Prometheus + Grafana — Cluster Monitoring',
          description: 'Real-time EKS cluster monitoring: CPU, memory, pod health, and custom application metrics',
          thumbnails: { medium: { url: 'https://placehold.co/320x180/0d1117/e3b341?text=Grafana+Monitor' } },
          channelId: 'platform-team',
          channelTitle: 'Platform Engineering',
        },
        statistics: { viewCount: '620', likeCount: '55' },
      },
    ],
  };

  // Return appropriate mock based on the URL pattern
  if (url.includes('search') || url.includes('videos') || url.includes('mostPopular')) {
    return mockPipelines;
  }
  if (url.includes('channels')) {
    return {
      items: [
        {
          id: 'devsecops-team',
          snippet: {
            title: 'DevSecOps Engineering',
            description: 'Enterprise DevSecOps CI/CD platform demonstrating Jenkins, GitHub Actions, Docker, Kubernetes, Terraform, and security scanning.',
            thumbnails: { default: { url: 'https://placehold.co/48x48/161b22/58a6ff?text=DS' } },
          },
          statistics: { subscriberCount: '128', videoCount: '6' },
        },
      ],
    };
  }

  return mockPipelines;
};
