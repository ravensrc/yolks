#!/usr/bin/env bash
set -euo pipefail
image=$1
path=$2
dir=$(mktemp -d)
name="smoke-${dir##*/}"
trap 'docker rm -f "$name" >/dev/null 2>&1 || true; sudo rm -rf "$dir"' EXIT
if [[ $path == installers/* ]]; then
    docker run --rm -v "$dir:/mnt/server" "$image" sh -ec 'cd /mnt/server && curl --version && git --version && jq --version && touch installed'
    test -f "$dir/installed"
    exit
fi

test "$(docker run --rm --entrypoint id "$image" -u)" != 0
sudo chown 988:988 "$dir"
run=(docker run --read-only --tmpfs /tmp --user 988:988 --cap-drop ALL --memory 768m
    -v "$dir:/home/container" -e AUTO_UPDATE=0 -e HYTALE_SERVER_SESSION_TOKEN=test)
sudo chmod 755 "$dir"
version=${path#*/}
case $path in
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
"${run[@]}" --rm -e STARTUP="$probe" "$image" 2>&1 | tee /tmp/version.log
grep -E "$pattern" /tmp/version.log
"${run[@]}" --rm -e 'VALUE=two words $(false)' -e 'STARTUP=test "$PWD" = /home/container && echo "{{VALUE}}" > marker' "$image"
grep -Fx 'two words $(false)' "$dir/marker"
status=0
"${run[@]}" --rm -e 'STARTUP=test -f marker && exit 42' "$image" || status=$?
test "$status" = 42
"${run[@]}" -d --name "$name" -e 'STARTUP=trap "exit 0" TERM; touch ready; while :; do sleep 1; done' "$image"
for i in {1..30}; do [[ -f $dir/ready ]] && break; sleep 1; done
test -f "$dir/ready"
docker stop -s TERM -t 8 "$name"
test "$(docker inspect -f '{{.State.ExitCode}}' "$name")" = 0
