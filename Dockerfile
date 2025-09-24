FROM ubuntu:22.04

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install essential packages
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    gnupg \
    software-properties-common \
    ca-certificates \
    build-essential \
    git \
    supervisor \
    && rm -rf /var/lib/apt/lists/*

# Install Tailscale
RUN curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/jammy.noarmor.gpg | tee /usr/share/keyrings/tailscale-archive-keyring.gpg >/dev/null \
    && curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/jammy.tailscale-keyring.list | tee /etc/apt/sources.list.d/tailscale.list \
    && apt-get update \
    && apt-get install -y tailscale

# Install Node.js 20.x (LTS)
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs

# Install Python 3 and pip
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

# Install common MCP dependencies
RUN npm install -g typescript ts-node pm2
RUN pip3 install --no-cache-dir \
    fastapi \
    uvicorn \
    httpx \
    pydantic \
    python-multipart \
    aiofiles

# Create app directory
WORKDIR /app

# Create directories
RUN mkdir -p /app/mcp-servers \
    && mkdir -p /app/logs \
    && mkdir -p /var/log/supervisor

# Copy configuration files
COPY start.sh /app/start.sh
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY health-check.py /app/health-check.py

# Make scripts executable
RUN chmod +x /app/start.sh

# Create a non-root user for security
RUN useradd -m -s /bin/bash mcpuser \
    && chown -R mcpuser:mcpuser /app

# Switch to non-root user for most operations
USER mcpuser

# Expose ports
EXPOSE 8080 8081 8082 8083 8084 8085

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD python3 /app/health-check.py || exit 1

# Use supervisor to manage multiple processes
USER root
CMD ["/app/start.sh"]