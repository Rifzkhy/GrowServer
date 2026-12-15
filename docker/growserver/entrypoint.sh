#!/usr/bin/env sh
set -eu

mkdir -p /app/configs /app/data /app/.cache /data/caddy

if [ ! -f /app/configs/server.toml ]; then
  cat <<'EOF' > /app/configs/server.toml
# GrowServer Docker Configuration

[server]
  host = "growtopia1.com"
  login_domain = "login.growserver.test"

[game]
  server_ports = [17091]
  switch_sub_server_ip = "growtopia1.com"
  default_cdn_server = "growserver-cache.netlify.app"
  cdn_server = "cdn.growserver.test"
  cdn_server_path = "growtopia/"
EOF
fi

exec bun run src/index.ts start:local
