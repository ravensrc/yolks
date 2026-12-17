FROM        dart:stable

LABEL org.opencontainers.image.source="https://github.com/ravensrc/yolks" \
      org.opencontainers.image.vendor="RavenSRC" \
      org.opencontainers.image.url="https://ravensrc.net"

LABEL       author="Alden Bansemer"

RUN         apt update \
            && apt -y install iproute2 git ca-certificates tzdata tini \
            && useradd -m -d /home/container container

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL SIGINT

COPY --chmod=755 ./entrypoint.sh /entrypoint.sh
ENTRYPOINT    ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]
