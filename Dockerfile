FROM caddy:2-builder AS caddy-builder
RUN xcaddy build --with github.com/caddy-dns/dynu@v1.0.0

FROM golang:1.25-alpine AS dynu-helper-builder
WORKDIR /src
COPY dynu-getroot.go .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /dynu-getroot ./dynu-getroot.go

FROM docker.io/headscale/headscale:v0.29.8-debug AS headscale

# Use Alpine for the runtime because railway-entrypoint.sh requires /bin/sh.
FROM alpine:3.22
RUN apk add --no-cache ca-certificates tzdata

COPY --from=headscale /ko-app/headscale /ko-app/headscale
COPY --chmod=0755 --from=caddy-builder /usr/bin/caddy /usr/local/bin/caddy
COPY --chmod=0755 --from=dynu-helper-builder /dynu-getroot /usr/local/bin/dynu-getroot
COPY config.yaml /etc/headscale/config.yaml
COPY Caddyfile /etc/caddy/Caddyfile
COPY --chmod=0755 railway-entrypoint.sh /usr/local/bin/railway-entrypoint

ENTRYPOINT ["/usr/local/bin/railway-entrypoint"]
