#!/usr/bin/env bash
# Publish the NuTex AI dashboard to https://dashboardise.de/nutex/ (password protected).
# The dashboard is static (HTML/CSS/JS) and is served by the Caddy of the ALLIQ project
# that already runs on the same server (/opt/alliq).
#
#   Update the dashboard:   SSH_TARGET=user@2.29.174.210 bash deploy/deploy.sh
#   First time (also adds /nutex to ALLIQ's Caddy, rebuilds its web container ~10 s):
#                           SSH_TARGET=user@2.29.174.210 bash deploy/deploy.sh --setup
set -euo pipefail

SSH_TARGET="${SSH_TARGET:?Set SSH_TARGET, e.g. SSH_TARGET=user@2.29.174.210}"
APP_DIR="${APP_DIR:-/opt/alliq}"
ALLIQ_LOCAL="${ALLIQ_LOCAL:-../InformationSE Prototyp}"
SUDO="${SUDO:-}"   # set SUDO=sudo if the SSH user is not root

cd "$(dirname "$0")/.."
TMP="$(mktemp -d)"
tar -czf "$TMP/nutex.tgz" index.html styles.css js
scp "$TMP/nutex.tgz" "$SSH_TARGET:/tmp/nutex.tgz"

if [ "${1:-}" = "--setup" ]; then
  scp "$ALLIQ_LOCAL/deploy/Caddyfile" "$SSH_TARGET:/tmp/alliq.Caddyfile"
  scp "$ALLIQ_LOCAL/docker-compose.yml" "$SSH_TARGET:/tmp/alliq.docker-compose.yml"
fi

ssh "$SSH_TARGET" "set -e
  $SUDO mkdir -p '$APP_DIR/nutex'
  $SUDO find '$APP_DIR/nutex' -mindepth 1 -delete
  $SUDO tar -xzf /tmp/nutex.tgz -C '$APP_DIR/nutex'
  rm -f /tmp/nutex.tgz
  if [ -f /tmp/alliq.Caddyfile ]; then
    $SUDO cp '$APP_DIR/deploy/Caddyfile' '$APP_DIR/deploy/Caddyfile.bak'
    $SUDO cp '$APP_DIR/docker-compose.yml' '$APP_DIR/docker-compose.yml.bak'
    $SUDO mv /tmp/alliq.Caddyfile '$APP_DIR/deploy/Caddyfile'
    $SUDO mv /tmp/alliq.docker-compose.yml '$APP_DIR/docker-compose.yml'
    cd '$APP_DIR' && $SUDO docker compose up -d --build web 2>&1 | tail -3
  fi
  echo 'NuTex dashboard published to $APP_DIR/nutex'"

rm -rf "$TMP"
echo "Done: https://dashboardise.de/nutex/"
