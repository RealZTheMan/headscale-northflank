#!/bin/sh
set -eu

DATA_DIR=/var/lib/headscale
ACME_DIR="$DATA_DIR/caddy"
mkdir -p "$DATA_DIR" "$ACME_DIR"
export XDG_DATA_HOME="$ACME_DIR"
export XDG_CONFIG_HOME="$ACME_DIR/config"

: "${HEADSCALE_TLS_HOSTNAME:?Set HEADSCALE_TLS_HOSTNAME}"
: "${HEADSCALE_SERVER_URL:?Set HEADSCALE_SERVER_URL}"
: "${DYNU_API_TOKEN:?Set DYNU_API_TOKEN in Railway}"

EXPECTED_URL="https://$HEADSCALE_TLS_HOSTNAME:28282"
if [ "$HEADSCALE_SERVER_URL" != "$EXPECTED_URL" ]; then
  echo "HEADSCALE_SERVER_URL must be $EXPECTED_URL" >&2
  exit 1
fi

# Resolve the exact Dynu DNS zone from Dynu itself; never guess the root domain.
DYNU_OWN_DOMAIN="$(/usr/local/bin/dynu-getroot)"
export DYNU_OWN_DOMAIN
echo "Resolved Dynu DNS zone: $DYNU_OWN_DOMAIN"

/ko-app/headscale serve &
HEADSCALE_PID=$!

/usr/local/bin/caddy run --config /etc/caddy/Caddyfile --adapter caddyfile &
CADDY_PID=$!

cleanup() {
  kill "$HEADSCALE_PID" "$CADDY_PID" 2>/dev/null || true
  wait "$HEADSCALE_PID" 2>/dev/null || true
  wait "$CADDY_PID" 2>/dev/null || true
}
trap cleanup INT TERM EXIT

while kill -0 "$HEADSCALE_PID" 2>/dev/null && kill -0 "$CADDY_PID" 2>/dev/null; do
  sleep 2
done

echo "Headscale or Caddy exited; stopping the other process." >&2
exit 1
