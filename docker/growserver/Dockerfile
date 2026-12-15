FROM caddy:2-alpine AS caddy-bin

FROM oven/bun:latest

RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates curl \
  && rm -rf /var/lib/apt/lists/*

COPY --from=caddy-bin /usr/bin/caddy /usr/bin/caddy

WORKDIR /app

COPY package.json bun.lock* ./
RUN bun install --frozen-lockfile

COPY . .
COPY docker/growserver/entrypoint.sh /usr/local/bin/growserver-entrypoint.sh
RUN chmod +x /usr/local/bin/growserver-entrypoint.sh

ENV NODE_ENV=production
ENV XDG_DATA_HOME=/data/caddy

EXPOSE 443/tcp 17091/udp 17900/tcp 17901/tcp 17902/tcp

ENTRYPOINT ["/usr/local/bin/growserver-entrypoint.sh"]
