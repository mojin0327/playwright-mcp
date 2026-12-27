# Node.js + Debian 12 (Bookworm)
FROM node:24-bookworm-slim

# Environment
ENV NODE_ENV=production
ENV DEBIAN_FRONTEND=noninteractive

# Install Chromium and system dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        chromium \
        fonts-liberation \
        fonts-noto-cjk \
        tini \
        libasound2 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Application directory
WORKDIR /app

# Install production dependencies
COPY package.json package-lock.json ./

RUN npm ci --omit=dev --no-audit --no-fund \
    && npm cache clean --force

# Copy Playwright MCP entry point
COPY cli.js ./

# Verify installation
RUN node --version \
    && chromium --version \
    && node /app/cli.js --version

# Prepare writable working directory
RUN mkdir -p /home/node/output \
    && chown node:node /home/node/output

# Run as non-root user
USER node

ENV HOME=/home/node

WORKDIR /home/node

# Start Playwright MCP
ENTRYPOINT ["/usr/bin/tini", "-s", "--", "node", "/app/cli.js", "--headless", "--browser", "chromium", "--executable-path", "/usr/bin/chromium", "--no-sandbox", "--isolated"]
