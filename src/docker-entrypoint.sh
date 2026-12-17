#!/bin/sh
# Bind-mounted ./data starts out root-owned when Docker creates it, which
# leaves SQLite and SpotiFLAC's session cache unwritable for uid 1000.
# Started as root, fix the ownership and drop to spotiflac; started with
# --user, just run the command.
set -e

if [ "$(id -u)" = "0" ]; then
    for dir in /app/data /home/spotiflac/.spotiflac; do
        mkdir -p "$dir"
        if [ "$(stat -c %u "$dir")" != "1000" ]; then
            chown -R 1000:1000 "$dir"
        fi
    done
    download_dir="${DOWNLOAD_PATH:-/app/downloads}"
    if [ -d "$download_dir" ] && ! setpriv --reuid=1000 --regid=1000 --init-groups test -w "$download_dir"; then
        echo "warning: $download_dir is not writable by uid 1000; downloads will fail" >&2
    fi
    exec setpriv --reuid=1000 --regid=1000 --init-groups "$@"
fi

exec "$@"
