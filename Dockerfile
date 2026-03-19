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
    && rm -rf /var/lib/apt/lists/*


RUN useradd -ms /bin/bash minetest
USER minetest
WORKDIR /home/minetest

COPY --from=builder /usr/src/minetest/bin /usr/local/bin/

RUN mkdir -p .minetest/games
WORKDIR /home/minetest/.minetest/games
RUN wget https://github.com/minetest/minetest_game/archive/refs/heads/master.tar.gz && \
    tar -xzf master.tar.gz && \
    mv minetest_game-master minetest_game && \
    rm master.tar.gz
WORKDIR /home/minetest


COPY minetest/minetest.conf /home/minetest/.minetest/minetest.conf

EXPOSE 30000/udp 30000/tcp


CMD ["minetestserver", "--config", "/home/minetest/.minetest/minetest.conf", "--gameid", "minetest_game", "--worldname", "world"]

