#!/bin/bash
cd /home/container || exit 1
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP
elixir --version

: "${STARTUP:?RavenSRC requires an Egg startup command}"
command=$(printf "%s" "$STARTUP" | sed -E 's/\{\{([A-Za-z_][A-Za-z_0-9]*)\}\}/${\1}/g') || exit 1
exec /bin/bash -c "$command"
