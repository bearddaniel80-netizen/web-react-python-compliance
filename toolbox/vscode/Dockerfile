FROM fedora:41
ENV USERNAME=developer

RUN dnf install -y \
      curl tar gzip git openssh-clients which procps-ng \
      java-21-openjdk-devel \
    && dnf clean all

RUN curl -fsSL https://code-server.dev/install.sh | sh

RUN useradd -m ${USERNAME} \
    && mkdir -p /home/${USERNAME}/workspace \
                /home/${USERNAME}/.local/share/code-server \
                /home/${USERNAME}/.config/code-server \
    && chown -R ${USERNAME}:${USERNAME} /home/${USERNAME}
ENV HOME=/home/${USERNAME}
USER ${USERNAME}

EXPOSE 8080
CMD ["code-server", "--bind-addr", "0.0.0.0:8080", "--auth", "none", \
     "--disable-telemetry", "/home/developer/workspace"]