#!/bin/bash

# Start Tailscale daemon
tailscaled --tun=userspace-networking &

# Authenticate with Tailscale
tailscale up --authkey=$TAILSCALE_AUTHKEY --hostname=$TAILSCALE_HOSTNAME --accept-routes

# Wait for Tailscale to connect
sleep 10

# Start your MCP servers here
# Example: node /app/mcp-servers/server1.js &
# Example: python3 /app/mcp-servers/server2.py &

# Keep container running and expose a simple HTTP server for health checks
python3 -m http.server $PORT --directory /app
