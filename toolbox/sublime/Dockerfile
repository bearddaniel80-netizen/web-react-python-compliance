FROM fedora:41
ARG TARGETARCH
ARG SUBLIME_BUILD=4215
ENV USERNAME=developer

RUN dnf install -y \
      curl tar xz xterm fontconfig dejavu-sans-mono-fonts xdg-utils \
      gtk3 libpng adwaita-icon-theme hicolor-icon-theme \
      gdk-pixbuf2-modules-extra librsvg2 dbus-x11 \
      xorg-x11-server-Xvfb xdpyinfo openbox x11vnc \
      novnc python3-websockify \
    && dnf clean all

RUN case "$TARGETARCH" in arm64) A=arm64 ;; *) A=x64 ;; esac \
    && curl -fsSL "https://download.sublimetext.com/sublime_text_build_${SUBLIME_BUILD}_${A}.tar.xz" \
         -o /tmp/sublime.tar.xz \
    && tar -xJf /tmp/sublime.tar.xz -C /opt \
    && rm /tmp/sublime.tar.xz \
    && ln -s /opt/sublime_text/sublime_text /usr/local/bin/subl

COPY --chmod=755 <<'EOF' /usr/local/bin/start.sh
#!/bin/sh
export DISPLAY=:1
Xvfb :1 -screen 0 ${RESOLUTION:-1600x900x24} -nolisten tcp &
until xdpyinfo >/dev/null 2>&1; do sleep 0.2; done
openbox &
x11vnc -display :1 -forever -shared -nopw -localhost -rfbport 5900 -quiet &
websockify --web /usr/share/novnc 6080 localhost:5900 &
subl --wait /home/developer/workspace
echo "subl exited with code $?"
sleep infinity
EOF

# exec subl --wait /home/developer/workspace

RUN useradd -m ${USERNAME} \
    && mkdir -p /tmp/fontcache /tmp/.X11-unix \
    && chmod 1777 /tmp/fontcache /tmp/.X11-unix \
    && mkdir -p /home/${USERNAME}/workspace /home/${USERNAME}/.config/sublime-text \
    && chown -R ${USERNAME}:${USERNAME} /home/${USERNAME} \
    && fc-cache -f

ENV HOME=/home/${USERNAME}
ENV XDG_CACHE_HOME=/tmp/fontcache
ENV XDG_RUNTIME_DIR=/tmp
ENV NO_AT_BRIDGE=1
USER ${USERNAME}

EXPOSE 6080
CMD ["/usr/local/bin/start.sh"]