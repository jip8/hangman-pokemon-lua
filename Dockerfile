FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    liblua5.1-0-dev \
    love \
    luarocks \
    lua-socket \
    lua-sec \
    lua-dkjson \
  && luarocks install redis-lua 2.0.4-1 --lua-version=5.1 \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY . /app

CMD ["love", "/app"]
