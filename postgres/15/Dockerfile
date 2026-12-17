# ----------------------------------
# Environment: Postgres DB
# ----------------------------------
FROM postgres:15-alpine

LABEL org.opencontainers.image.source="https://github.com/ravensrc/yolks" \
      org.opencontainers.image.vendor="RavenSRC" \
      org.opencontainers.image.url="https://ravensrc.net"

LABEL author="Parker"

RUN adduser -D -h /home/container container

RUN     apk add --no-cache curl iproute2 ca-certificates fontconfig git openssl sqlite tar tzdata
USER container
ENV HOME /home/container
WORKDIR /home/container


COPY --chmod=755 --chown=root:root ./entrypoint.sh /entrypoint.sh
ENTRYPOINT         ["/entrypoint.sh"]
