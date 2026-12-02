# Railway DERP relay

Standalone Tailscale DERP server for Railway TCP Proxy.

Required variables:
- DERP_HOSTNAME: a Dynu-managed hostname with a CNAME to this service's Railway TCP proxy domain.
- DYNU_API_KEY: Dynu API key (use a Railway cross-service variable reference).
- ACME_EMAIL: optional ACME contact address.

The container obtains a TLS certificate through Dynu DNS-01 and serves DERP directly on TCP 8443. STUN is disabled because Railway TCP Proxy does not expose UDP. Configure Headscale's DERP map with this hostname and Railway's externally assigned TCP proxy port.
