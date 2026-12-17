FROM        rust:1.56-slim

LABEL org.opencontainers.image.source="https://github.com/ravensrc/yolks" \
      org.opencontainers.image.vendor="RavenSRC" \
      org.opencontainers.image.url="https://ravensrc.net"

# Debian 11 is out of support; its packages (incl. security updates) now live on archive.debian.org
RUN         sed -i -e 's#deb.debian.org#archive.debian.org#g' -e 's#security.debian.org#archive.debian.org#g' /etc/apt/sources.list

LABEL       author="Ethan Coward"

RUN         apt update \
                && apt -y install git dnsutils curl iproute2 ffmpeg tini pkg-config \
                && useradd -m -d /home/container container

USER        container
ENV         USER=container HOME=/home/container CARGO_HOME=/home/container/.cargo
WORKDIR     /home/container

STOPSIGNAL SIGINT

COPY --chmod=755 ./entrypoint.sh /entrypoint.sh
ENTRYPOINT    ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]
