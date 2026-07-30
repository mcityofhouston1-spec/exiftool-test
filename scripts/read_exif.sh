#!/usr/bin/env bash
# read_exif.sh — read metadata from an image using exiftool
# Usage: ./read_exif.sh [-j] [-g] [-t tag1,tag2,...] <file>
#   -j            output JSON (uses exiftool -j). If jq is installed, output is pretty-printed.
#   -g            show group names (-g1)
#   -t tag1,tag2  comma-separated list of tags to show (e.g. -t DateTimeOriginal,Model)
# Examples:
#   ./read_exif.sh image.jpg
#   ./read_exif.sh -j image.jpg
#   ./read_exif.sh -t DateTimeOriginal,Model image.jpg
#   ./read_exif.sh -j -g -t GPSLatitude,GPSLongitude image.jpg

set -euo pipefail

usage() {
  cat <<EOF
Usage: $0 [-j] [-g] [-t tag1,tag2,...] <file>
  -j            output JSON
  -g            show group names (exiftool -g1)
  -t tags       comma-separated list of tags to request (no spaces)
Examples:
  $0 image.jpg
  $0 -j image.jpg
  $0 -t DateTimeOriginal,Model image.jpg
EOF
  exit 1
}

# Check exiftool availability
if ! command -v exiftool >/dev/null 2>&1; then
  echo "exiftool not found. Install it (macOS: brew install exiftool, Debian/Ubuntu: sudo apt install libimage-exiftool-perl, Windows: choco install exiftool) and try again." >&2
  exit 2
fi

# Defaults
json=false
group=false
tags=""

while getopts ":jgt:" opt; do
  case "$opt" in
    j) json=true ;;
    g) group=true ;;
    t) tags="$OPTARG" ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))

if [ $# -ne 1 ]; then
  usage
fi
file="$1"

if [ ! -e "$file" ]; then
  echo "File not found: $file" >&2
  exit 3
fi

# Build exiftool arguments
args=()

$json && args+=("-j")
$group && args+=("-g1")

if [ -n "$tags" ]; then
  IFS=',' read -r -a tarr <<< "$tags"
  for tag in "${tarr[@]}"; do
    # add a leading dash if user didn't include it
    if [[ "$tag" == -* ]]; then
      args+=("$tag")
    else
      args+=("-$tag")
    fi
  done
else
  # default: show all available tags
  args+=("-all")
fi

args+=("$file")

# Run exiftool
if $json && command -v jq >/dev/null 2>&1; then
  exiftool "${args[@]}" | jq
else
  exiftool "${args[@]}"
fi
