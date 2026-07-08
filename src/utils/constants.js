import SecurityIcon from '@mui/icons-material/Security';
import HomeIcon from '@mui/icons-material/Home';
import CodeIcon from '@mui/icons-material/Code';
import BuildIcon from '@mui/icons-material/Build';
import CloudIcon from '@mui/icons-material/Cloud';
import MonitorIcon from '@mui/icons-material/Monitor';
import StorageIcon from '@mui/icons-material/Storage';
import AccountTreeIcon from '@mui/icons-material/AccountTree';
import BugReportIcon from '@mui/icons-material/BugReport';
import AssessmentIcon from '@mui/icons-material/Assessment';
import SettingsIcon from '@mui/icons-material/Settings';
import LockIcon from '@mui/icons-material/Lock';
import LayersIcon from '@mui/icons-material/Layers';

// Application display name
export const APP_NAME = 'DevSecOps Platform';

// Sidebar navigation categories — maps to DevSecOps pipeline stages and topics
export const categories = [
  { name: 'Dashboard',          icon: <HomeIcon /> },
  { name: 'CI/CD Pipelines',   icon: <AccountTreeIcon /> },
  { name: 'Security Scans',    icon: <SecurityIcon /> },
  { name: 'SAST',              icon: <BugReportIcon /> },
  { name: 'Container Scans',   icon: <LayersIcon /> },
  { name: 'Infrastructure',    icon: <CloudIcon /> },
  { name: 'Kubernetes',        icon: <StorageIcon /> },
  { name: 'Monitoring',        icon: <MonitorIcon /> },
  { name: 'Code Quality',      icon: <CodeIcon /> },
  { name: 'Build Artifacts',   icon: <BuildIcon /> },
  { name: 'Compliance',        icon: <LockIcon /> },
  { name: 'Reports',           icon: <AssessmentIcon /> },
  { name: 'Settings',          icon: <SettingsIcon /> },
];

// Demo / placeholder content for local development
// In production, these come from your CI/CD API or monitoring system
export const demoThumbnailUrl   = 'https://placehold.co/320x180/0d1117/58a6ff?text=DevSecOps+Pipeline';
export const demoChannelUrl     = '/channel/devsecops-team';
export const demoVideoUrl       = '/video/pipeline-overview';
export const demoChannelTitle   = 'DevSecOps Engineering';
export const demoVideoTitle     = 'Enterprise CI/CD Pipeline — Full DevSecOps Walkthrough';
export const demoProfilePicture = 'https://placehold.co/48x48/161b22/58a6ff?text=DS';