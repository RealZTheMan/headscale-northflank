FROM golang:1.27.4-alpine AS builder
RUN go install tailscale.com/cmd/derper@latest \
 && go install github.com/go-acme/lego/v4/cmd/lego@latest

FROM alpine:3.22
RUN apk add --no-cache ca-certificates
COPY --from=builder /go/bin/derper /usr/local/bin/derper
COPY --from=builder /go/bin/lego /usr/local/bin/lego
COPY derp/entrypoint.sh /usr/local/bin/derp-entrypoint
RUN chmod 0755 /usr/local/bin/derp-entrypoint
ENTRYPOINT ["/usr/local/bin/derp-entrypoint"]
