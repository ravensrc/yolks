FROM        node:22-trixie-slim

LABEL org.opencontainers.image.source="https://github.com/ravensrc/yolks" \
      org.opencontainers.image.vendor="RavenSRC" \
      org.opencontainers.image.url="https://ravensrc.net"

RUN			apt-get update && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y && apt-get install -y --no-install-recommends \
	build-essential \
	ca-certificates \
	curl \
	dnsutils \
	ffmpeg \
	git \
	iproute2 \
	iputils-ping \
	libnss3 \
	libsqlite3-dev \
	libtool \
	python3 \
	python3-dev \
	sqlite3 \
	tar \
	tini \
	tzdata \
	zip \
	&& rm -rf /var/lib/apt/lists/*

RUN       	npm install --global typescript@5 ts-node@10 @types/node@22 && npm cache clean --force

RUN npm install --global npm@12.2.3 && npm cache clean --force
RUN useradd -m -d /home/container container
USER container
ENV USER=container
ENV			HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL	SIGINT

COPY        --chown=root:root --chmod=755 ./entrypoint.sh /entrypoint.sh
ENTRYPOINT	["/usr/bin/tini", "-g", "--"]
CMD			["/entrypoint.sh"]
