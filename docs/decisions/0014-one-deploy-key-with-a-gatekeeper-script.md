# 0014. One deploy key, limited by a gatekeeper script

- Status: accepted
- Date: 2026-12-25

## Context

GitHub Actions has to put a finished build on the server and make it live (roadmap 1.4). It needs
an SSH key for that, and the key is stored outside our control. If it leaks, the damage should
stop at the website: no shell, no root, no way to other services on the server.

Two actions are needed: upload files into `releases/<sha>/`, and point the `current` link at that
release in one step. `rrsync` (a restricted rsync, package `rsync-rrsync`) covers only the first;
it cannot switch a link.

## Options considered

How to limit the key:

1. **One key with our own forced-command script** that allows exactly two requests. One secret,
   one place with the rules. Cost: the script is security code that we have to get right.
2. **Two keys**, one tied to `rrsync` and one to an "activate" script. Less logic of our own.
   Cost: two secrets to store and rotate, and the activate script still has to be written.
3. **A normal key for an unprivileged user.** Nothing to build. Cost: a leaked key is a shell on
   the server.

Who may switch the link (this needs write access to the folder that contains it, `/srv/site`):

- **A. `deploy` owns `/srv/site`.** No root rights involved. Cost: a bug in the script could let a
  thief point `current` at another folder.
- **B. A sudo rule for one root-owned script.** The link is better protected. Cost: a bug in that
  script runs as root.

## Decision

Option 1 with A. The `deploy` role installs `/usr/local/bin/site-deploy` (owned by root) and ties
the key to it in `authorized_keys` with `restrict,command="..."`. Whoever holds the key can
already replace the site's content, so protecting the link adds little, while B would give an
internet-facing account a path to root.

## Consequences

- Tested on the lab over SSH with a throwaway key. Refused: a shell, a terminal, `rm -rf`, an
  injected command, sftp, port forwarding, `..` paths, downloads, an unknown or shortened sha. An
  absolute path (`/tmp/...`) is read as a path inside `releases/`. An uploaded symlink is stored
  in a form that leads nowhere.
- 600 page requests while the link was switched 16 times: all answered 200.
- Rollback needs nothing extra: it is `activate` with an older sha. The five most recently
  activated releases are kept, and the live one is never deleted.
- The script is a plain file, not a template (the site root arrives as an argument), so
  `make lint` checks it with shellcheck.
- For the deploy job: `rrsync` refuses `..` in options too. Write `--link-dest=/<old sha>/`, where
  `/` means `releases/`, not `--link-dest=../<old sha>/`.
- What a leaked key can still do: replace the site's pages, and fill the disk with uploads (no
  size limit). Answer to a leak: remove the public key with Ansible, make a new pair.
- A folder left by a broken upload counts as one of the five until newer releases push it out.
