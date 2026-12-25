#!/usr/bin/bash
# The gatekeeper for the deploy key (roadmap step 1.4). Installed as /usr/local/bin/site-deploy.
# sshd starts it for every login with that key, whatever the client asked for, because of
# command="..." in deploy's authorized_keys. The client's request arrives as text in
# SSH_ORIGINAL_COMMAND: it is compared here, never executed.
#
#   rsync --server ...   upload files, only below <site root>/releases (rrsync enforces that)
#   activate <sha>       make that release live; a rollback is the same with an older sha
#   anything else        refused
#
# Usage: site-deploy <site root>     (the root comes from authorized_keys, not from the client)
set -euo pipefail
export LC_ALL=C PATH=/usr/bin          # fixed, so nothing depends on the caller's settings

site_root="${1:?usage: site-deploy <site root>}"
releases="$site_root/releases"
request="${SSH_ORIGINAL_COMMAND:-}"
keep=5                                 # releases to keep, the live one included

log()    { logger -t site-deploy -- "$1" || true; }     # read with: journalctl -t site-deploy
refuse() { log "refused: $1"; echo "site-deploy: $1" >&2; exit 1; }

# Delete all but the most recently activated releases. Only names that look like a commit are
# considered, so the placeholder stays; the live release is skipped whatever its date.
prune() {
  local live="$1" name kept=1
  while read -r _ name; do
    [[ "$name" =~ ^[0-9a-f]{40}$ && "$name" != "$live" ]] || continue
    kept=$((kept + 1))
    if (( kept > keep )); then rm -rf -- "${releases:?}/$name"; fi
  done < <(find "$releases" -mindepth 1 -maxdepth 1 -type d -printf '%T@ %f\n' | sort -rn)
}

activate() {
  local sha="$1"
  # Exactly 40 characters, 0-9 and a-f: no "/", no "..", no spaces, so it can only be a folder name.
  [[ "$sha" =~ ^[0-9a-f]{40}$ ]] || refuse "activate needs a full 40-character commit sha"
  [[ -d "$releases/$sha" && ! -L "$releases/$sha" ]] || refuse "no such release: $sha"
  [[ -f "$releases/$sha/en/index.html" ]] || refuse "release has no en/index.html: $sha"

  touch -- "$releases/$sha"            # its date now means "last activated"; prune sorts by it

  # Prepare the new link under another name, then rename it over the old one. The rename is one
  # step for the kernel, so a visitor gets the old site or the new one, never "no site".
  # -T: treat "current" as the link itself, not as the folder it points to.
  ln -sfn -- "releases/$sha" "$site_root/current.new"
  mv -fT -- "$site_root/current.new" "$site_root/current"
  log "live: $sha"
  echo "live: $sha"

  # The site is already switched: a failed clean-up is worth a warning, not a failed deploy.
  prune "$sha" || echo "site-deploy: warning: could not remove every old release" >&2
}

case "$request" in
  # rrsync ships with rsync. It reads SSH_ORIGINAL_COMMAND itself and rejects paths outside the
  # folder. -wo = write only; -munge = uploaded symlinks are made unusable (the site has none).
  "rsync --server "*) exec /usr/bin/rrsync -wo -munge "$releases" ;;
  "activate "*)       activate "${request#activate }" ;;
  *)                  refuse "only an rsync upload or 'activate <sha>' is allowed" ;;
esac
