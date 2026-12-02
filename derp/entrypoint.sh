#!/bin/sh
set -eu

: "${DERP_HOSTNAME:?Set DERP_HOSTNAME}"
: "${DYNU_API_KEY:?Set DYNU_API_KEY}"
: "${ACME_EMAIL:=admin@${DERP_HOSTNAME}}"
export DYNU_API_KEY
export DYNU_POLLING_INTERVAL="${DYNU_POLLING_INTERVAL:-5}"
export DYNU_PROPAGATION_TIMEOUT="${DYNU_PROPAGATION_TIMEOUT:-600}"

LEGO_DIR=/var/lib/lego
CERT_DIR=/var/lib/derp-certs
mkdir -p "$LEGO_DIR" "$CERT_DIR"

echo "Requesting/renewing DERP TLS certificate for $DERP_HOSTNAME using Dynu DNS-01."
/usr/local/bin/lego --path "$LEGO_DIR" --email "$ACME_EMAIL" --dns dynu --domains "$DERP_HOSTNAME" --accept-tos run

cp "$LEGO_DIR/certificates/$DERP_HOSTNAME.crt" "$CERT_DIR/$DERP_HOSTNAME.crt"
cp "$LEGO_DIR/certificates/$DERP_HOSTNAME.key" "$CERT_DIR/$DERP_HOSTNAME.key"
chmod 0600 "$CERT_DIR/$DERP_HOSTNAME.key"

echo "Starting DERP on internal TCP :8443 (STUN disabled; Railway TCP proxy is TCP-only)."
exec /usr/local/bin/derper \
  --hostname="$DERP_HOSTNAME" \
  --certmode=manual \
  --certdir="$CERT_DIR" \
  --a=:8443 \
  --stun-port=0
