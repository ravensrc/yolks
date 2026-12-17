# Default the TZ environment variable to UTC.
TZ=${TZ:-UTC}
export TZ

# Set environment variable that holds the Internal Docker IP
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

# Switch to the container's working directory
cd /home/container || exit 1

# Print Erlang's version
printf "\033[1m\033[33mcontainer@ravensrc~ \033[0merl -noshell -eval 'erlang:display(erlang:system_info(system_version))' -eval 'init:stop()'\n"
erl -noshell -eval 'erlang:display(erlang:system_info(system_version))' -eval 'init:stop()'

: "${STARTUP:?RavenSRC requires an Egg startup command}"
command=$(printf "%s" "$STARTUP" | sed -E 's/\{\{([A-Za-z_][A-Za-z_0-9]*)\}\}/${\1}/g') || exit 1
exec /bin/ash -c "$command"
