# =============================================================================
# Enterprise DevSecOps Platform — Multi-Stage Dockerfile
# =============================================================================
#
# Stage 1 (builder):   Installs dependencies and builds the React production bundle
# Stage 2 (production): Serves the static build using nginx:alpine (no Node.js in prod)
#
# Benefits of multi-stage build:
#   - Final image contains only nginx + static files (~25MB vs ~1GB)
#   - No dev dependencies, build tools, or source code in the production image
#   - Smaller attack surface for security scans
# =============================================================================

# --- Stage 1: Build ---
FROM node:20-alpine AS builder

# Set working directory
WORKDIR /app

# Copy dependency manifests first for layer caching
# (only re-runs npm install if package.json changes)
COPY package*.json ./

# Install production + dev dependencies needed for the build
RUN npm ci --quiet

# Copy application source code
COPY . .

# Build the React production bundle into /app/build
RUN npm run build

# =============================================================================

# --- Stage 2: Production ---
FROM nginx:alpine AS production

# Remove default nginx static assets
RUN rm -rf /usr/share/nginx/html/*

# Copy the built React app from the builder stage
COPY --from=builder /app/build /usr/share/nginx/html

# Copy custom nginx config (optional — falls back to default if not present)
# COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 80 (nginx default)
EXPOSE 80

# Health check — Kubernetes liveness/readiness probes rely on this
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:80/ || exit 1

# Start nginx in foreground mode (required for Docker)
CMD ["nginx", "-g", "daemon off;"]
