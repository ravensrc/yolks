#!/usr/bin/env bash
set -euo pipefail
image=$1
path=$2
dir=$(mktemp -d)
name="smoke-${dir##*/}"
trap 'docker rm -f "$name" >/dev/null 2>&1 || true; sudo rm -rf "$dir"' EXIT
if [[ $path == installers/* ]]; then
    mkdir "$dir/install" "$dir/server"
    cat > "$dir/install/install.sh" <<'SCRIPT'
set -eu
cd /mnt/server
curl --version
git --version
jq --version
if touch /mnt/install/unexpected 2>/dev/null; then exit 1; fi
printf '%s\n' "$INSTALL_VALUE" > installed
exit "$INSTALL_STATUS"
SCRIPT
    install=(docker run --rm -t --security-opt=no-new-privileges
        --cap-drop SETPCAP --cap-drop MKNOD --cap-drop AUDIT_WRITE --cap-drop NET_RAW --cap-drop SYS_CHROOT
        --tmpfs /tmp:rw,exec,nosuid,size=64m -v "$dir/install:/mnt/install:ro" -v "$dir/server:/mnt/server"
        -e 'INSTALL_VALUE=RavenSRC test')
    "${install[@]}" -e INSTALL_STATUS=0 "$image" sh /mnt/install/install.sh
    grep -Fx 'RavenSRC test' "$dir/server/installed"
    status=0
    "${install[@]}" -e INSTALL_STATUS=42 "$image" sh /mnt/install/install.sh || status=$?
    test "$status" = 42
    exit
fi

uid=$(docker run --rm --entrypoint id "$image" -u)
test "$uid" -gt 0
sudo chown 988:988 "$dir"
run=(docker run --read-only --tmpfs /tmp --user 988:988 --cap-drop ALL --memory 768m
    -v "$dir:/home/container" -e AUTO_UPDATE=0 -e HYTALE_SERVER_SESSION_TOKEN=test)
sudo chmod 755 "$dir"
version=${path#*/}
case $path in
    games/source) probe='rcon --help'; pattern='--type' ;;
    voice/mumble) probe='mumble-server --version'; pattern='1\.5\.' ;;
    games/rust) probe='node --version'; pattern='^v24\.' ;;
    java/*) probe='java -version'; pattern="version \"(1\\.)?$version[.\"]" ;;
    nodejs*) probe='node -v'; pattern="^v$version\\." ;;
    python*) probe='python --version'; pattern="Python $version\\." ;;
    go/*) probe='go version'; pattern="go$version\\." ;;
    dotnet/*) probe='dotnet --version'; pattern="^$version\\." ;;
    rust/*) probe='rustc --version'; pattern='rustc 1\.100\.' ;;
    erlang/*) probe="erl -noshell -eval 'erlang:display(erlang:system_info(otp_release)), halt().'"; pattern='"29"' ;;
    bun/*) probe='bun --version'; pattern='^1\.4\.' ;;
    dart/*) probe='dart --version'; pattern='Dart SDK version: 3\.14\.' ;;
    elixir/*) probe='elixir --version'; pattern='Elixir 1\.20\.' ;;
    *) probe='echo ready'; pattern=ready ;;
esac
output=$("${run[@]}" --rm -e STARTUP="$probe" "$image" 2>&1) || { echo "$output"; exit 1; }
printf '%s\n' "$output"
grep -E -- "$pattern" <<< "$output"
printf 'stop\n' | "${run[@]}" --rm -i -e 'STARTUP=read -r input && test "$input" = stop && echo console-ok' "$image" | grep -Fx console-ok
"${run[@]}" --rm -e 'VALUE=two words $(false)' -e 'STARTUP=test "$PWD" = /home/container && echo "{{VALUE}}" > marker' "$image"
grep -Fx 'two words $(false)' "$dir/marker"
status=0
"${run[@]}" --rm -e 'STARTUP=test -f marker && exit 42' "$image" || status=$?
test "$status" = 42
if [[ $path == games/rust ]]; then
    status=0
    "${run[@]}" --rm -e RCON_PORT=28016 -e RCON_PASS=test -e 'HOSTNAME=Two Words' \
        -e 'STARTUP=test \"{{HOSTNAME}}\" = "Two Words" && exit 43' "$image" || status=$?
    test "$status" = 43
fi
if [[ $path == games/hytale ]]; then
    # Supply deterministic release metadata and never fetch or run a real plugin in CI.
    "${run[@]}" --rm -i --entrypoint sh "$image" -c 'cat > mock-curl && chmod 755 mock-curl' <<'MOCK'
#!/bin/sh
case "$*" in
    *api.github.com*)
        printf '{"assets":[{"name":"sourcequery.jar","browser_download_url":"https://github.com/physgun-com/hytale-sourcequery/releases/download/v1/sourcequery.jar","digest":"sha256:%s"}]}' "$TEST_SHA" ;;
    *)
        while [ "$1" != -o ]; do shift; done
        printf fixture > "$2" ;;
esac
MOCK
    plugin=("${run[@]}" --rm -v "$dir/mock-curl:/usr/local/bin/curl:ro"
        -e INSTALL_SOURCEQUERY_PLUGIN=1 -e 'STARTUP=grep -Fx fixture mods/hytale-sourcequery.jar')
    if "${plugin[@]}" -e TEST_SHA="$(printf '%064d' 0)" "$image"; then exit 1; fi
    test ! -e "$dir/mods/hytale-sourcequery.jar"
    "${plugin[@]}" -e TEST_SHA="$(printf fixture | sha256sum | cut -d' ' -f1)" "$image"
fi
"${run[@]}" -d --name "$name" -e 'STARTUP=trap "exit 0" TERM; touch ready; while :; do sleep 1; done' "$image"
for i in {1..30}; do [[ -f $dir/ready ]] && break; sleep 1; done
test -f "$dir/ready"
docker stop -s TERM -t 8 "$name"
test "$(docker inspect -f '{{.State.ExitCode}}' "$name")" = 0
