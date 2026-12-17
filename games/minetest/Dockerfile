FROM 		ubuntu:22.04

LABEL org.opencontainers.image.source="https://github.com/ravensrc/yolks" \
      org.opencontainers.image.vendor="RavenSRC" \
      org.opencontainers.image.url="https://ravensrc.net"
ENV         DEBIAN_FRONTEND noninteractive

RUN         apt update -y \
			&& apt install -y curl ca-certificates openssl git tar gnupg2 sqlite3 fontconfig tzdata iproute2 libfreetype6 software-properties-common \
			&& useradd -d /home/container -m container

RUN			add-apt-repository -y ppa:minetestdevs/stable
RUN			apt update && apt -y install minetest

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

COPY        ./entrypoint.sh /entrypoint.sh
CMD         [ "/bin/bash", "/entrypoint.sh" ]
