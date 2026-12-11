#!/usr/bin/env bash
# Convert any screen recording to an MP4 that plays inline on a phone and loads on cellular.
# Usage: to-phone-mp4.sh in.webm [out.mp4] [--slow]   (--slow also writes a 0.25x copy next to it)
set -euo pipefail
in="$1"; out="${2:-${in%.*}.mp4}"; [[ "$out" == "--slow" ]] && out="${in%.*}.mp4"
vf="scale='min(1080,iw)':-2"
ffmpeg -y -loglevel error -i "$in" -vf "$vf" -c:v libx264 -preset slow -crf 26 -pix_fmt yuv420p -movflags +faststart -an "$out"
if [[ " $* " == *" --slow "* ]]; then
  ffmpeg -y -loglevel error -i "$out" -vf "setpts=4*PTS" -c:v libx264 -crf 26 -pix_fmt yuv420p -movflags +faststart -an "${out%.mp4}-slow.mp4"
  echo "${out%.mp4}-slow.mp4"
fi
echo "$out"
