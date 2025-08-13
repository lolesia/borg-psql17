# syntax = docker/dockerfile:latest

FROM ubuntu:22.04 AS base
ARG TARGETARCH

LABEL maintainer='modem7'


FROM base AS base-amd64
ENV S6_OVERLAY_ARCH=x86_64

FROM base AS base-arm64
ENV S6_OVERLAY_ARCH=aarch64

FROM base-${TARGETARCH}${TARGETVARIANT}

ARG S6_OVERLAY_VERSION=3.2.0.0

# Add S6 Overlay
ADD https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-${S6_OVERLAY_ARCH}.tar.xz /tmp/s6-overlay.tar.xz
ADD https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-noarch.tar.xz /tmp

# Add S6 optional symlinks
ADD https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-symlinks-noarch.tar.xz /tmp
ADD https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-symlinks-arch.tar.xz /tmp

ENV LANG='en_US.UTF-8'                   \
    LANGUAGE='en_US.UTF-8'               \
    TERM='xterm'                         \
    S6_LOGGING="1"                       \
    S6_VERBOSITY="0"                     \
    S6_CMD_WAIT_FOR_SERVICES_MAXTIME="0" \
    TZ="Europe/London"                   \
    DEBIAN_FRONTEND=noninteractive

RUN <<EOF
    set -xe && \
    apt-get update && apt-get upgrade -y && \
    apt-get install -y xz-utils

    tar -C / -Jxpf /tmp/s6-overlay.tar.xz && \
    tar -C / -Jxpf /tmp/s6-overlay-noarch.tar.xz && \
    tar -C / -Jxpf /tmp/s6-overlay-symlinks-noarch.tar.xz && \
    tar -C / -Jxpf /tmp/s6-overlay-symlinks-arch.tar.xz

    apt install -y \
        curl \
        gnupg \
        ca-certificates     \
        util-linux            \
        libacl1-dev libacl1 \
        libssl-dev \
        liblz4-dev \
        libfuse3-dev \
        libfuse-dev  \
        libzstd-dev \
        libxxhash-dev \
        build-essential \
        pkg-config \
        python3-pkgconfig \
        python3-dev \
        fuse3                \
        libacl1             \
        libxxhash0           \
        logrotate           \
        liblz4-1           \
        openssl             \
        sshfs               \
        xxhash               \
        lsb-release \
        postgresql-client \
        && rm -rf /var/lib/apt/lists/*


    mkdir -p /etc/borgmatic.d/
    mkdir -p /root/
EOF

COPY --link requirements.txt /


RUN apt update && apt install -y \
    python3 \
    python3-pip \
    python3-setuptools \
    && rm -rf /var/lib/apt/lists/*



RUN --mount=type=cache,id=pip,target=/root/.cache,sharing=locked \
    set -xe && \
    python3 -m pip install -U pip && \
    python3 -m pip install -Ur requirements.txt && \
    borgmatic --bash-completion > "$(pkg-config --variable=completionsdir bash-completion)"/borgmatic



RUN echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list && \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /etc/apt/trusted.gpg.d/postgresql.gpg && \
    apt update && \
    apt install -y postgresql-17 && \
    rm -rf /var/lib/apt/lists/*


COPY --chmod=744 --link root/ /

VOLUME /root/.borgmatic
VOLUME /root/.config/borg
VOLUME /root/.cache/borg

HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=3 CMD borgmatic config validate

ENTRYPOINT [ "/init" ]
