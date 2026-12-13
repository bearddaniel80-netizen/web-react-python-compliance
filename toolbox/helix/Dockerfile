# syntax=docker/dockerfile:1.7
# ---------- Common Git Stage ----------
FROM alpine:latest AS assembly

ENV GIT_BASE=github.com/bearddaniel80-netizen

RUN --mount=type=cache,target=/var/cache/apk \
    apk update && \
    apk add git

RUN git clone --depth=1 https://${GIT_BASE}/ansible-playbooks-lib.git /playbook

FROM alpine:edge

# ENV DISPLAY=:0

ENV USERNAME=developer

WORKDIR /app

COPY --from=assembly /playbook/helix.yml .

RUN apk --no-cache --update add ansible sudo xterm font-dejavu

RUN ansible-playbook helix.yml

RUN adduser -D ${USERNAME}

ENV HOME=/home/${USERNAME}

RUN apk --no-cache add fontconfig && fc-cache -f

USER ${USERNAME}

CMD ["xterm", "-geometry", "140x45", "-fa", "DejaVu Sans Mono", "-fs", "18", "-bg", "black", "-fg", "white", "-e", "sh", "-c", "(sleep 2; kill -WINCH $$) & exec hx"]