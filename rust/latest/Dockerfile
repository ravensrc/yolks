FROM rust:1.100-slim

LABEL org.opencontainers.image.source="https://github.com/ravensrc/yolks" \
      org.opencontainers.image.vendor="RavenSRC" \
      org.opencontainers.image.url="https://ravensrc.net"

LABEL       author="Ethan Coward"

RUN         apt-get update && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y \
                && apt-get -y install --no-install-recommends git dnsutils curl iproute2 ffmpeg tini pkg-config \
                && rm -rf /var/lib/apt/lists/* && useradd -m -d /home/container container

USER        container
ENV         USER=container HOME=/home/container CARGO_HOME=/home/container/.cargo
WORKDIR     /home/container

COPY --chmod=755 ./entrypoint.sh /entrypoint.sh
ENTRYPOINT    ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]
