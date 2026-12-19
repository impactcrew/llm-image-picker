#!/bin/sh
# Image search for the img skill. Run it from the project folder with sh:
#
#   sh search.sh check
#       Says which keys are set up: "pexels: yes|no" and "pixabay: yes|no".
#   sh search.sh pexels|pixabay "<search words>" <how many> <any|landscape|portrait|square> <output file>
#       Saves the source's JSON answer to the output file and prints
#       "saved <file> (HTTP <code>)", or the reason it could not.
#
# Keys (PEXELS_API_KEY, PIXABAY_API_KEY) are looked for, in order, in:
#   1. the environment
#   2. the .env file in the current folder, for keys kept with one project
#   3. the file named by PACK_KEYS_FILE_IMAGE_SEARCH, set by an app that
#      keeps one keys file for this pack across every project
#   4. ~/.config/llm-image-picker/config, the keys file shared by every tool
# The script never prints a key and never puts one on a command line: it
# reaches curl through curl's own configuration on standard input.
set -eu

from_file() {
  [ -n "$2" ] && [ -f "$2" ] && [ -r "$2" ] || return 0
  sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*//p" "$2" 2>/dev/null | tail -n 1 | tr -d "\"'\r[:space:]"
}

key_for() {
  value=$(printenv "$1" 2>/dev/null || true)
  [ -n "$value" ] || value=$(from_file "$1" .env)
  [ -n "$value" ] || value=$(from_file "$1" "$(printenv PACK_KEYS_FILE_IMAGE_SEARCH 2>/dev/null || true)")
  [ -n "$value" ] || value=$(from_file "$1" "${HOME:-}/.config/llm-image-picker/config")
  printf '%s' "$value"
}

if [ "${1:-}" = "check" ]; then
  if [ -n "$(key_for PEXELS_API_KEY)" ]; then echo "pexels: yes"; else echo "pexels: no"; fi
  if [ -n "$(key_for PIXABAY_API_KEY)" ]; then echo "pixabay: yes"; else echo "pixabay: no"; fi
  exit 0
fi

if [ "$#" -ne 5 ]; then
  echo "usage: sh search.sh check | sh search.sh pexels|pixabay \"<words>\" <count> <any|landscape|portrait|square> <output file>" >&2
  exit 2
fi

source_name=$1
query=$2
count=$3
orientation=$4
out=$5

case "$count" in
  ''|*[!0-9]*) echo "The count must be a number." >&2; exit 2 ;;
esac

case "$source_name" in
  pexels)
    key=$(key_for PEXELS_API_KEY)
    [ -n "$key" ] || { echo "no key: PEXELS_API_KEY was not found"; exit 3; }
    [ "$count" -gt 80 ] && count=80
    [ "$count" -lt 1 ] && count=1
    case "$orientation" in
      landscape|portrait|square) shape="orientation=$orientation" ;;
      *) shape="" ;;
    esac
    config=$(printf 'header = "Authorization: %s"\n' "$key")
    url=https://api.pexels.com/v1/search
    ;;
  pixabay)
    key=$(key_for PIXABAY_API_KEY)
    [ -n "$key" ] || { echo "no key: PIXABAY_API_KEY was not found"; exit 3; }
    [ "$count" -gt 200 ] && count=200
    [ "$count" -lt 3 ] && count=3
    case "$orientation" in
      landscape) shape="orientation=horizontal" ;;
      portrait) shape="orientation=vertical" ;;
      *) shape="orientation=all" ;;
    esac
    config=$(printf 'data-urlencode = "key=%s"\n' "$key")
    url=https://pixabay.com/api/
    ;;
  *)
    echo "The source must be pexels or pixabay." >&2
    exit 2
    ;;
esac

mkdir -p "$(dirname "$out")"

if [ "$source_name" = pexels ]; then
  set -- --data-urlencode "query=$query" --data-urlencode "per_page=$count"
else
  set -- --data-urlencode "q=$(printf '%s' "$query" | cut -c 1-100)" --data-urlencode "per_page=$count" \
    --data-urlencode "image_type=all" --data-urlencode "safesearch=true"
fi
[ -n "$shape" ] && set -- "$@" --data-urlencode "$shape"

code=$(printf '%s\n' "$config" | curl -sS -G -K - "$@" -o "$out" -w "%{http_code}" "$url") || {
  echo "The search could not reach $source_name."
  exit 4
}
echo "saved $out (HTTP $code)"
[ "$code" = 200 ] || exit 5
