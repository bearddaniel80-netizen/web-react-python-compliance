FROM alpine:latest

RUN apk update && apk add --no-cache \
    podman podman-compose fuse-overlayfs \
    iptables ip6tables nftables

RUN mkdir -p /etc/containers && printf '[storage]\ndriver = "vfs"\n' > /etc/containers/storage.conf

WORKDIR /app

CMD [ "podman-compose", "--in-pod=false", "--env-file", "common.env", "up" ]