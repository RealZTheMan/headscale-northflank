# Headscale on Northflank

This repository builds the official Headscale v0.29.8 debug container for a small single-instance deployment.

## Northflank service settings

- Build from this repository's `main` branch using its Dockerfile.
- Public HTTP port: `8080` (Northflank terminates public HTTPS).
- Persistent volume mounted at `/var/lib/headscale`.
- One replica only.
- Set runtime environment variable `HEADSCALE_SERVER_URL` to the service's generated HTTPS URL.
- Keep metrics and gRPC private; do not expose them publicly.

The SQLite database and Noise private key are stored under `/var/lib/headscale`.
The DERP map is fetched from Tailscale's public DERP map. No embedded DERP or STUN listener is enabled.

Do not commit authentication keys, private keys, or other secrets to this repository.
