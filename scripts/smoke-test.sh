#!/usr/bin/env bash
# Visits the live site like a guest and checks that it serves commit <sha>.
# Needs no key: it sees only what every visitor sees.
set -euo pipefail

sha="${1:?usage: smoke-test.sh <full commit sha> [site address]}"
site="${2:-https://vadymherman.dev}"
get=(curl --silent --show-error --max-time 10)

# 1. The right release. A few tries, so one network hiccup is not reported as a broken site.
for try in 1 2 3 4 5; do
  page="$("${get[@]}" --fail "$site/en/" || true)"
  [[ "$page" =~ \<meta\ name=\"?build\"?\ content=\"?$sha ]] && break
  if (( try == 5 )); then echo "FAILED: $site/en/ does not serve $sha" >&2; exit 1; fi
  sleep 3
done
echo "ok: $site/en/ serves $sha"

# 2. The packed copy is used (scripts/precompress.sh).
encoding="$("${get[@]}" --output /dev/null --header 'Accept-Encoding: br' \
  --write-out '%header{content-encoding}' "$site/en/")"
[[ "$encoding" == br ]] || { echo "FAILED: no brotli copy was sent (got '$encoding')" >&2; exit 1; }
echo "ok: sent as brotli"

# 3. A missing page is still an honest 404.
status="$("${get[@]}" --output /dev/null --write-out '%{http_code}' "$site/en/no-such-page/")"
[[ "$status" == 404 ]] || { echo "FAILED: a missing page answers $status, not 404" >&2; exit 1; }
echo "ok: a missing page answers 404"
