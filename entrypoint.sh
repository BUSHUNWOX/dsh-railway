#!/bin/sh
set -eu
umask 077
export DSH_HOME="${DSH_HOME:-/root/.dsh}"
mkdir -p "$DSH_HOME" /root/workspace
cp /opt/dsh-official/dsh-server-host-page.js "$DSH_HOME/dsh-server-host-page.js"
cp /opt/dsh-official/host-page.patch.yml "$DSH_HOME/host-page.patch.yml"
node /opt/dsh-official/proxy.mjs &
cd /root/workspace
# Fixed launch token plugin (installed once into the persistent volume).
if [ ! -d "$DSH_HOME/profiles/web/node_modules/dsh-static-token" ]; then
  dsh plugin --profile web add dsh-static-token || true
fi
set -- dsh --patch "$DSH_HOME/host-page.patch.yml" --profile web --no-open --port 3081
if [ -n "${TRUSTED_HOST:-}" ]; then
  set -- "$@" --trusted-host "$TRUSTED_HOST"
fi
# Plugin installs/purges make dsh exit expecting a restart; Railway only
# restarts on failure, so keep relaunching dsh inside the container.
while true; do
  "$@" || true
  echo "dsh exited; restarting in 2s"
  sleep 2
done
