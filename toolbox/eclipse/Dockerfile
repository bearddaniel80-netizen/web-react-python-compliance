FROM fedora:41
ARG TARGETARCH
ARG ECLIPSE_RELEASE=2025-09
ENV USERNAME=developer

RUN dnf install -y \
      curl tar gzip xterm fontconfig dejavu-sans-mono-fonts xdg-utils \
      java-21-openjdk-devel \
      gtk3 nss alsa-lib libXtst libXScrnSaver mesa-libgbm libdrm \
      at-spi2-core cups-libs libxkbcommon webkit2gtk4.1 \
      adwaita-icon-theme hicolor-icon-theme \
      gdk-pixbuf2-modules-extra librsvg2 dbus-x11 \
      xorg-x11-server-Xvfb xdpyinfo openbox x11vnc \
      novnc python3-websockify \
    && dnf clean all

RUN case "$TARGETARCH" in arm64) A=aarch64 ;; *) A=x86_64 ;; esac \
    && curl -fsSL "https://www.eclipse.org/downloads/download.php?file=/technology/epp/downloads/release/${ECLIPSE_RELEASE}/R/eclipse-java-${ECLIPSE_RELEASE}-R-linux-gtk-${A}.tar.gz&r=1" \
         -o /tmp/eclipse.tar.gz \
    && tar -xzf /tmp/eclipse.tar.gz -C /opt \
    && rm /tmp/eclipse.tar.gz \
    && ln -s /opt/eclipse/eclipse /usr/local/bin/eclipse

COPY --chmod=755 <<'EOF' /usr/local/bin/start.sh
#!/bin/sh
export DISPLAY=:1
Xvfb :1 -screen 0 ${RESOLUTION:-1600x900x24} -nolisten tcp &
until xdpyinfo >/dev/null 2>&1; do sleep 0.2; done
openbox &
x11vnc -display :1 -forever -shared -nopw -localhost -rfbport 5900 -quiet &
websockify --web /usr/share/novnc 6080 localhost:5900 &
exec eclipse -data /home/developer/workspace
EOF

RUN useradd -m ${USERNAME} \
    && mkdir -p /tmp/fontcache /tmp/.X11-unix \
    && chmod 1777 /tmp/fontcache /tmp/.X11-unix \
    && chown -R ${USERNAME}:${USERNAME} /opt/eclipse \
    && mkdir -p /home/${USERNAME}/workspace /home/${USERNAME}/.eclipse \
    && chown -R ${USERNAME}:${USERNAME} /home/${USERNAME} \
    && fc-cache -f

ENV HOME=/home/${USERNAME}
ENV XDG_CACHE_HOME=/tmp/fontcache
ENV NO_AT_BRIDGE=1
USER ${USERNAME}

EXPOSE 6080
CMD ["/usr/local/bin/start.sh"]