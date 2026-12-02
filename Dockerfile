FROM docker.io/headscale/headscale:v0.29.8-debug

COPY config.yaml /etc/headscale/config.yaml

CMD ["serve"]
