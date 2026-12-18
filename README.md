# rtcw-server

Docker image for a Return to Castle Wolfenstein multiplayer server: [iortcw](https://github.com/iortcw/iortcw) 1.51c (`iowolfded` + the multiplayer game module), built from source. Retail 1.41 clients can join.

**No game data is included.** Mount your RTCW `Main` folder (with `mp_pak0.pk3`…`mp_pak5.pk3`, `mp_bin.pk3`, `pak0.pk3`) read-only at `/gamedata/main`. The pk3s are linked into a temporary base path at start, so the container works with a read-only root filesystem plus an exec-enabled `/tmp` tmpfs (`--tmpfs /tmp:exec`; the server binary runs from there).

- Runs as an unprivileged user and needs no capabilities.
- `/rtcw` is the home path (configs, logs). `main/server.cfg` is created only if missing; it sets voting on and an objective map rotation.
- GitHub Actions builds `ghcr.io/danpowell88/rtcw-server:latest` on every push and weekly.

## Run

```sh
docker run -d --name rtcw -p 27960:27960/udp \
  -v /path/to/RTCW/Main:/gamedata/main:ro -v /path/to/rtcw-data:/rtcw \
  --read-only --tmpfs /tmp:exec --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e HOSTNAME="My RTCW server" ghcr.io/danpowell88/rtcw-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `27960` | UDP port |
| `HOSTNAME` | `RTCW` | Server name |
| `GAMETYPE` | `5` | 5 objective, 6 stopwatch, 7 checkpoint |
| `START_MAP` | `mp_beach` | First map |
| `MAXCLIENTS` | `16` | Player slots |
| `EXTRA_ARGS` | | Extra `+set`/`+exec` arguments |
