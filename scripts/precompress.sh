#!/usr/bin/env bash
# Packs the text files of a finished build: index.html gets index.html.br and index.html.gz next
# to it (`make precompress`; CI runs it after `make check`). Caddy sends the packed copy the
# browser supports ("precompressed" in the Caddyfile), so it never compresses during a visit.
set -euo pipefail

cd "$(dirname "$0")/.."
dir="${1:-public}"

command -v brotli >/dev/null || { echo "brotli is missing (Fedora: sudo dnf install brotli)" >&2; exit 1; }
[[ -f "$dir/en/index.html" ]] || { echo "no build in $dir (run make check first)" >&2; exit 1; }

# Text only: woff2 fonts and images are compressed already. Under 512 bytes the saving is
# smaller than the packaging.
text=( -type f -size +511c "(" -name '*.html' -o -name '*.xml' -o -name '*.txt' -o -name '*.svg'
       -o -name '*.css' -o -name '*.js' -o -name '*.json' ")" )

# Strongest level, because this happens once per build. --keep: the original stays, for clients
# that accept neither format. gzip --no-name: no timestamp inside, so equal input = equal output.
find "$dir" "${text[@]}" -exec brotli --quality=11 --keep --force -- {} +
find "$dir" "${text[@]}" -exec gzip -9 --no-name --keep --force -- {} +

echo "Home page, bytes sent (plain / gzip / brotli):" \
  "$(stat -c %s "$dir/en/index.html") / $(stat -c %s "$dir/en/index.html.gz") / $(stat -c %s "$dir/en/index.html.br")"
