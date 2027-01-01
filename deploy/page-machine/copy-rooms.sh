#!/bin/sh
# Copies rooms, packages and chess profiles from the private bucket to the volume.
# The machine has no access to the bucket: export runs where gcloud can read it,
# import on the machine, and nothing is left in between.
#   ./copy-rooms.sh export BUCKET | ssh MACHINE ./copy-rooms.sh import GAMES_IMAGE
# Run it with the games stopped on the machine and no game in progress on Cloud Run.
# The bucket is only read. Both sides print a number of files: they must be equal.
set -eu
case "${1:-}" in
export)
  bucket=$2
  umask 077; work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
  mkdir -p "$work/rooms/packages" "$work/chess"
  # A failed listing stops here: it must not pass for an empty bucket.
  present=$(gcloud storage ls "gs://$bucket/")
  copy() {
    if printf '%s\n' "$present" | grep -qxF "gs://$bucket/$1/"; then gcloud storage rsync --recursive "gs://$bucket/$1" "$2" >&2
    else echo "no $1/ in the bucket" >&2; fi
  }
  copy rooms "$work/rooms"
  copy packages "$work/rooms/packages"
  copy chess "$work/chess"
  echo "exported: $(find "$work" -type f | wc -l | tr -d ' ')" >&2
  tar -C "$work" -cf - rooms chess
  ;;
import)
  docker run --rm -i --user 0 --network none -v retro-museum_games-data:/data "$2" sh -ec '
    if [ -n "$(find /data -type f | head -1)" ]; then echo "the volume already holds files: nothing copied" >&2; exit 1; fi
    tar -C /data --no-same-owner -xf -
    chown -R node:node /data; chmod 700 /data/rooms /data/chess
    echo "imported: $(find /data -type f | wc -l)"'
  ;;
*) echo "usage: copy-rooms.sh export BUCKET | copy-rooms.sh import GAMES_IMAGE" >&2; exit 2 ;;
esac
