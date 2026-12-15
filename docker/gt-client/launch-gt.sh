#!/usr/bin/env sh
set -eu

export HOME="/home/neko"
export DISPLAY=":99.0"
export WINEPREFIX="/home/neko/.wine"
export WINEARCH="win64"
export WINEDEBUG="-all"

CADDY_CRT="/usr/local/share/ca-certificates/growserver-caddy.crt"
GT_EXE="/opt/growtopia/Growtopia.exe"

# Wait for Xvfb display to accept connections
while ! xdotool getdisplaygeometry >/dev/null 2>&1; do
  sleep 0.5
done

# Initialize Wine prefix once and import Caddy root CA into Wine's Root store
if [ ! -f "$WINEPREFIX/.initialized" ]; then
  wineboot --init || true
  if [ -f "$CADDY_CRT" ]; then
    wine certutil -addstore -f Root "$CADDY_CRT" >/dev/null 2>&1 || true
  fi
  touch "$WINEPREFIX/.initialized"
fi

# Wait until Growtopia.exe is mounted into ./client-files/
while [ ! -f "$GT_EXE" ]; do
  echo "[gt-launch] waiting for $GT_EXE (place Growtopia PC files in ./client-files/)"
  sleep 3
done

cd /opt/growtopia

# Launch Growtopia.exe and keep window borderless fullscreen
wine "$GT_EXE" &
WINE_PID=$!

(
  while kill -0 "$WINE_PID" 2>/dev/null; do
    wmctrl -r "Growtopia" -b add,fullscreen >/dev/null 2>&1 || true
    sleep 2
  done
) &

wait "$WINE_PID"
