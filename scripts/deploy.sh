#!/usr/bin/env bash
# Puts the finished build in ./public online as release <sha>: upload, then activate.
# Run by the deploy job in CI. The server's side is the gatekeeper script (ADR 0014), which
# allows exactly these two requests.
#
#   DEPLOY_KEY_FILE     private half of the deploy key (required)
#   DEPLOY_HOST         default: vadymherman.dev (lab: its address)
#   DEPLOY_KNOWN_HOSTS  file with the server's pinned host key (default: scripts/deploy_known_hosts)
set -euo pipefail

cd "$(dirname "$0")/.."
sha="${1:?usage: deploy.sh <full commit sha>}"
key="${DEPLOY_KEY_FILE:?set DEPLOY_KEY_FILE to the private deploy key}"
target="deploy@${DEPLOY_HOST:-vadymherman.dev}"
known_hosts="${DEPLOY_KNOWN_HOSTS:-scripts/deploy_known_hosts}"

[[ "$sha" =~ ^[0-9a-f]{40}$ ]] || { echo "not a full commit sha: $sha" >&2; exit 1; }

# Refuse to publish a build under the wrong name: the page itself says which commit it is.
grep -Eq "<meta name=\"?build\"? content=\"?$sha" public/en/index.html \
  || { echo "public/ was not built from $sha" >&2; exit 1; }

# -F /dev/null + IdentitiesOnly: no personal SSH settings, only this key. BatchMode: fail instead
# of asking a question nobody can answer in CI. StrictHostKeyChecking=yes: talk only to a server
# whose host key is in our file, and never add a new one by itself.
ssh=(ssh -F /dev/null -i "$key" -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=15
     -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$known_hosts" -o GlobalKnownHostsFile=/dev/null)

# The path is relative to releases/ on the server (rrsync adds the front part). --checksum: when a
# deploy is repeated, compare contents, because dates differ in every build.
echo "== upload $sha"
rsync --recursive --checksum --stats -e "${ssh[*]}" public/ "$target:$sha/" \
  | grep -E '^(Number of (created|regular) files|Total (file size|transferred))'

echo "== activate"
"${ssh[@]}" "$target" "activate $sha"
