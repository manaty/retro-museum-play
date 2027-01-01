#!/bin/sh
# Copies rooms, packages and chess profiles from the private bucket to the volume.
# Run on the machine with the games stopped here and no game in progress there.
# The bucket is only read. Usage: copy-rooms.sh BUCKET GAMES_IMAGE
set -eu
bucket=$1 image=$2
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT; chmod 700 "$work"
mkdir -p "$work/rooms/packages" "$work/chess"
# A prefix with no object does not exist: no saved room, or nobody signed in yet.
copy() { if gcloud storage ls "gs://$bucket/$1/" >/dev/null; then gcloud storage rsync --recursive "gs://$bucket/$1" "$2"; else echo "nothing under $1/: check the message above"; fi; }
copy rooms "$work/rooms"
copy packages "$work/rooms/packages"
copy chess "$work/chess"
docker run --rm --user 0 --network none -v "$work:/from:ro" -v retro-museum_games-data:/data "$image" \
  sh -c 'cp -R /from/. /data/ && chown -R node:node /data && chmod 700 /data/rooms /data/chess && find /data -type f | wc -l'
echo "expected: $(find "$work" -type f | wc -l | tr -d ' ')"
