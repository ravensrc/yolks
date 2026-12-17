#!/bin/bash

#
# Copyright (c) 2021 Matthew Penner
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#

sleep 1

# Default the TZ environment variable to UTC.
TZ=${TZ:-UTC}
export TZ

# Set environment variable that holds the Internal Docker IP
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

# Switch to the container's working directory
cd /home/container || exit 1

if [[ ${AUTO_UPDATE:-1} == 1 && -n $SRCDS_APPID ]]; then
    args=(+force_install_dir /home/container +login "${STEAM_USER:-anonymous}")
    [[ -n $STEAM_USER && -n $STEAM_PASS ]] && args+=("$STEAM_PASS")
    [[ -n $STEAM_USER && -n $STEAM_AUTH ]] && args+=("$STEAM_AUTH")
    args+=(+app_update "$SRCDS_APPID")
    [[ -n $SRCDS_BETAID ]] && args+=(-beta "$SRCDS_BETAID")
    [[ -n $SRCDS_BETAPASS ]] && args+=(-betapassword "$SRCDS_BETAPASS")
    [[ -n $HLDS_GAME ]] && args+=(+app_set_config 90 mod "$HLDS_GAME")
    [[ -n $VALIDATE ]] && args+=(validate)
    ./steamcmd/steamcmd.sh "${args[@]}" +quit || exit $?
fi

: "${STARTUP:?RavenSRC requires an Egg startup command}"
command=$(printf "%s" "$STARTUP" | sed -E 's/\{\{([A-Za-z_][A-Za-z_0-9]*)\}\}/${\1}/g') || exit 1
exec /bin/bash -c "$command"
