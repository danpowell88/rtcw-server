#!/bin/sh
# Link the retail pk3s and the server-side game module into a base path, keep configs in /rtcw, run iowolfded.
set -eu
BASE=/tmp/rtcw-base
mkdir -p "$BASE/main" /rtcw/main
for f in /gamedata/main/* /gamedata/Main/*; do
  [ -f "$f" ] || continue
  n=$(basename "$f")
  case "$(echo "$n" | tr 'A-Z' 'a-z')" in *.pk3) ln -sf "$f" "$BASE/main/$n" ;; esac
done
ls "$BASE"/main/*.pk3 >/dev/null 2>&1 || { echo "No .pk3 files under /gamedata/main (mount your RTCW Main folder there)." >&2; exit 1; }
cp -f /opt/rtcw-template/iowolfded "$BASE/iowolfded"
cp -f /opt/rtcw-template/main/*.so "$BASE/main/"
[ -e /rtcw/main/server.cfg ] || cp /opt/server.cfg /rtcw/main/server.cfg
cd "$BASE"
exec ./iowolfded +set fs_basepath "$BASE" +set fs_homepath /rtcw +set dedicated 2 +set net_port "$PORT" \
  +set sv_hostname "$HOSTNAME" +set sv_maxclients "$MAXCLIENTS" +set g_gametype "$GAMETYPE" \
  +exec server.cfg ${EXTRA_ARGS} +map "$START_MAP"
