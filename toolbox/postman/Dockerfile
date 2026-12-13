FROM fedora:41
ARG TARGETARCH
ENV USERNAME=developer

RUN dnf install -y \
      curl tar gzip xterm fontconfig dejavu-sans-mono-fonts xdg-utils \
      gtk3 nss alsa-lib libXtst libXScrnSaver mesa-libgbm libdrm \
      at-spi2-core cups-libs libxkbcommon \
    && dnf clean all

RUN case "$TARGETARCH" in arm64) A=linux_arm64 ;; *) A=linux_64 ;; esac \
    && curl -fsSL "https://dl.pstmn.io/download/latest/${A}" -o /tmp/postman.tar.gz \
    && tar -xzf /tmp/postman.tar.gz -C /opt \
    && rm /tmp/postman.tar.gz \
    && ln -s "$(find /opt/Postman -maxdepth 2 -type f -name Postman | head -1)" /usr/local/bin/postman

RUN useradd -m ${USERNAME} && fc-cache -f
ENV HOME=/home/${USERNAME}
USER ${USERNAME}

CMD ["postman", "--no-sandbox"]