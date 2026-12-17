# Return to Castle Wolfenstein multiplayer dedicated server: iortcw (MP) built from source.
# No game data is included.
ARG IORTCW_REF=1.51c

FROM debian:trixie-slim AS build
ARG IORTCW_REF
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates git make gcc g++ libc6-dev && \
    rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "${IORTCW_REF}" https://github.com/iortcw/iortcw.git /src/iortcw && \
    make -C /src/iortcw/MP -j"$(nproc)" BUILD_CLIENT=0 BUILD_SERVER=1 BUILD_GAME_SO=1 BUILD_GAME_QVM=0 \
      BUILD_RENDERER_REND2=0 USE_INTERNAL_LIBS=1 USE_CURL=0 USE_VOIP=0 USE_CODEC_OPUS=0 USE_OPENAL=0 USE_MUMBLE=0 release
RUN mkdir -p /out/main && \
    cp "$(find /src/iortcw/MP/build -name 'iowolfded.*' -type f | head -1)" /out/iowolfded && \
    find /src/iortcw/MP/build -name 'qagame.mp.*.so' -exec cp {} /out/main/ \; && \
    ls -la /out /out/main

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Return to Castle Wolfenstein server (iortcw)" \
      org.opencontainers.image.source="https://github.com/danpowell88/rtcw-server"
RUN useradd -r -u 10001 -m -d /home/rtcw -s /usr/sbin/nologin rtcw && mkdir -p /rtcw && chown rtcw:rtcw /rtcw
COPY --from=build /out /opt/rtcw-template
COPY entrypoint.sh server.cfg /opt/
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=27960 \
    HOSTNAME="RTCW" \
    START_MAP=mp_beach \
    GAMETYPE=5 \
    MAXCLIENTS=16 \
    EXTRA_ARGS=""
# /rtcw: home path (configs, logs) - persisted. /gamedata/main: read-only retail Main folder.
VOLUME ["/rtcw"]
USER rtcw
EXPOSE 27960/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
