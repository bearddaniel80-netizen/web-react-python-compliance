# syntax=docker/dockerfile:1
FROM fedora:43

ARG TARGETARCH

RUN dnf install -y \
      xorg-x11-server-Xvfb openbox x11vnc novnc python3-websockify \
      dbus-x11 libXi libXrender libXtst libXext fontconfig freetype \
      gtk3 mesa-libGL dejavu-sans-fonts dejavu-sans-mono-fonts \
      curl tar gzip git python3 python3-pip \
 && dnf clean all

# Latest PyCharm for the build architecture
RUN set -eu; \
    case "$TARGETARCH" in \
      arm64) DIST=linuxARM64 ;; \
      amd64) DIST=linux ;; \
      *) echo "unsupported arch: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://download.jetbrains.com/product?code=PCP&latest&distribution=$DIST" -o /tmp/pycharm.tar.gz; \
    mkdir -p /opt/pycharm; \
    tar -xzf /tmp/pycharm.tar.gz -C /opt/pycharm --strip-components=1; \
    rm /tmp/pycharm.tar.gz

RUN useradd -m developer \
 && install -d -o developer -g developer /home/developer/project

COPY --chmod=755 <<'EOF' /usr/local/bin/start.sh
#!/bin/sh
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
Xvfb :1 -screen 0 "${RESOLUTION:-1600x900x24}" &
sleep 2
export DISPLAY=:1
openbox &
x11vnc -display :1 -forever -shared -nopw -localhost -rfbport 5900 -quiet &
websockify --web /usr/share/novnc 6080 localhost:5900 &
exec dbus-launch --exit-with-session /opt/pycharm/bin/pycharm.sh /home/developer/project
EOF

USER developer
WORKDIR /home/developer/project
EXPOSE 6080
CMD ["/usr/local/bin/start.sh"]