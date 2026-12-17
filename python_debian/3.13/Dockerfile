FROM        python:3.13-slim-bookworm

LABEL org.opencontainers.image.source="https://github.com/ravensrc/yolks" \
      org.opencontainers.image.vendor="RavenSRC" \
      org.opencontainers.image.url="https://ravensrc.net"

LABEL       author="Michael Parker"

RUN         apt-get update && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y \
            && apt-get -y --no-install-recommends install git gcc g++ ca-certificates dnsutils curl iproute2 ffmpeg procps tini \
            && rm -rf /var/lib/apt/lists/* && useradd -m -d /home/container container

RUN python -m pip install --no-cache-dir --upgrade pip==26.3.1

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL SIGINT

COPY --chmod=755 ./entrypoint.sh /entrypoint.sh
ENTRYPOINT    ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]
