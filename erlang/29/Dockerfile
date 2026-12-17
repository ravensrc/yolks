FROM erlang:29-alpine

LABEL org.opencontainers.image.source="https://github.com/ravensrc/yolks" \
      org.opencontainers.image.vendor="RavenSRC" \
      org.opencontainers.image.url="https://ravensrc.net"

LABEL       author="Pascal Zarrad"

LABEL       org.opencontainers.image.licenses=MIT

RUN         apk upgrade --no-cache && apk add --no-cache tini ca-certificates curl git openssl sqlite tar tzdata iproute2 \
				&& adduser -D -h /home/container container

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

COPY        ./entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/sbin/tini", "-g", "--"]
CMD         [ "/bin/ash", "/entrypoint.sh" ]
