#!/bin/sh
set -eu

DATA_DIR=/var/lib/headscale
ACME_DIR="$DATA_DIR/acme"
mkdir -p "$DATA_DIR" "$ACME_DIR"

# Refuse to boot in cleartext or with a stale deployment hostname.
: "${HEADSCALE_SERVER_URL:?Set HEADSCALE_SERVER_URL to the full HTTPS URL, including Railway TCP proxy port}"
: "${HEADSCALE_TLS_HOSTNAME:?Set HEADSCALE_TLS_HOSTNAME to the certificate hostname}"

case "$HEADSCALE_SERVER_URL" in
  https://*) ;;
  *) echo "HEADSCALE_SERVER_URL must use https://" >&2; exit 1 ;;
esac

if [ "${HEADSCALE_SERVER_URL#https://}" != "$HEADSCALE_TLS_HOSTNAME:28282" ]; then
  echo "HEADSCALE_SERVER_URL must be https://$HEADSCALE_TLS_HOSTNAME:28282" >&2
  exit 1
fi

export HEADSCALE_SERVER_URL
export HEADSCALE_TLS_LETSENCRYPT_HOSTNAME="$HEADSCALE_TLS_HOSTNAME"
export HEADSCALE_TLS_LETSENCRYPT_CHALLENGE_TYPE=HTTP-01
export HEADSCALE_TLS_LETSENCRYPT_LISTEN=0.0.0.0:80
export HEADSCALE_TLS_LETSENCRYPT_CACHE_DIR="$ACME_DIR"

# The same Headscale process handles both HTTP-01 validation (80) and
# the Tailscale control protocol over TLS (8080 forwarded through TCP proxy).
exec /usr/local/bin/headscale serve
