FROM ubuntu:latest AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    libirrlicht-dev \
    libgettextpo-dev \
    libsqlite3-dev \
    libcurl4-openssl-dev \
    libzstd-dev \
    liblua5.4-dev \
    libgmp-dev \
    libjsoncpp-dev \
    prometheus-cpp-dev \
    wget \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/src
RUN git clone --recursive --depth 1 https://github.com/minetest/minetest.git
WORKDIR /usr/src/minetest
RUN cmake . -DENABLE_PROMETHEUS=1 -DBUILD_SERVER=1 -DBUILD_CLIENT=0
RUN make -j$(nproc)
RUN make install

FROM ubuntu:latest


RUN apt-get update && apt-get install -y --no-install-recommends \
    libirrlicht-dev \
    libsqlite3-dev \
    libcurl4-openssl-dev \
    libzstd-dev \
    liblua5.4-dev \
    libgmp-dev \
    libjsoncpp-dev \
    prometheus-cpp-dev \
    wget \
    ca-certificates \
    git \
    && rm -rf /var/lib/apt/lists/*


RUN useradd -ms /bin/bash minetest
RUN mkdir -p /var/lib/minetest/games /var/lib/minetest/.luanti /var/lib/minetest/.minetest /etc/minetest && \
    ln -s /var/lib/minetest/games /var/lib/minetest/.luanti/games && \
    ln -s /var/lib/minetest/games /var/lib/minetest/.minetest/games && \
    chown -R minetest:minetest /var/lib/minetest /etc/minetest
USER minetest
ENV HOME=/var/lib/minetest
WORKDIR /var/lib/minetest

COPY --from=builder /usr/local/bin/luantiserver /usr/local/bin/luantiserver
COPY --from=builder /usr/local/share/luanti /usr/local/share/luanti
USER root
RUN chmod +x /usr/local/bin/luantiserver
USER minetest

RUN mkdir -p /var/lib/minetest/.minetest/games/
RUN git clone https://github.com/minetest/minetest_game.git /var/lib/minetest/.minetest/games/minetest_game

EXPOSE 30000/udp 30000/tcp

CMD ["luantiserver", "--config", "/etc/minetest/minetest.conf", "--gameid", "minetest_game", "--worldname", "world"]

