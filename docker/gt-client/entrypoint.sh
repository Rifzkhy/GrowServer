#!/usr/bin/env sh
set -eu

GROWSERVER_HOST="${GROWSERVER_HOST:-growserver}"
CADDY_ROOT_CRT="/certs/caddy/caddy/pki/authorities/local/root.crt"
SYSTEM_CA_CRT="/usr/local/share/ca-certificates/growserver-caddy.crt"

# 1. Resolve GrowServer container IP and map Growtopia + GrowServer domains in /etc/hosts
GROWSERVER_IP=""
ATTEMPTS=0
while [ -z "$GROWSERVER_IP" ] && [ "$ATTEMPTS" -lt 30 ]; do
  GROWSERVER_IP=$(getent hosts "$GROWSERVER_HOST" | awk '{print $1}' | head -n 1 || true)
  if [ -z "$GROWSERVER_IP" ]; then
    ATTEMPTS=$((ATTEMPTS + 1))
    sleep 1
  fi
done

if [ -n "$GROWSERVER_IP" ]; then
  # Strip any previous managed entries before appending fresh mapping
  grep -v "growserver-managed" /etc/hosts > /tmp/hosts.clean || true
  cat /tmp/hosts.clean > /etc/hosts
  rm -f /tmp/hosts.clean

  cat <<EOF >> /etc/hosts
$GROWSERVER_IP growtopia1.com www.growtopia1.com growtopia2.com www.growtopia2.com login.growserver.test cdn.growserver.test # growserver-managed
EOF
  echo "[gt-entrypoint] mapped Growtopia domains to $GROWSERVER_IP ($GROWSERVER_HOST)"
else
  echo "[gt-entrypoint] warning: could not resolve $GROWSERVER_HOST; /etc/hosts not updated"
fi

# 2. Wait for Caddy internal root CA certificate from GrowServer and trust it system-wide
CERT_WAIT=0
while [ ! -f "$CADDY_ROOT_CRT" ] && [ "$CERT_WAIT" -lt 45 ]; do
  CERT_WAIT=$((CERT_WAIT + 1))
  sleep 1
done

if [ -f "$CADDY_ROOT_CRT" ]; then
  cp "$CADDY_ROOT_CRT" "$SYSTEM_CA_CRT"
  update-ca-certificates || true
  echo "[gt-entrypoint] imported Caddy root CA into system trust store"
else
  echo "[gt-entrypoint] warning: Caddy root CA not found at $CADDY_ROOT_CRT"
fi

# Ensure Wine prefix directory is owned by neko
mkdir -p /home/neko/.wine
chown -R neko:neko /home/neko/.wine

# 3. Hand off to Neko's supervisord (starts Xvfb, Openbox, PulseAudio, Neko WebRTC, and Growtopia)
if [ "$#" -gt 0 ]; then
  exec "$@"
fi
exec /usr/bin/supervisord -c /etc/neko/supervisord.conf
