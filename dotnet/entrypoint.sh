#!/bin/bash
cd /home/container || exit 1

# Set environment variable that holds the Internal Docker IP
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

# set this variable, dotnet needs it even without it it reports to `dotnet --info` it can not start any aplication without this
export DOTNET_ROOT="${DOTNET_ROOT:-/usr/share/dotnet}"

# print the dotnet version on startup
printf "\033[1m\033[33mcontainer@ravensrc~ \033[0mdotnet --version\n"
dotnet --version

# Replace Startup Variables

: "${STARTUP:?RavenSRC requires an Egg startup command}"
command=$(printf "%s" "$STARTUP" | sed -E 's/\{\{([A-Za-z_][A-Za-z_0-9]*)\}\}/${\1}/g') || exit 1
exec /bin/bash -c "$command"
