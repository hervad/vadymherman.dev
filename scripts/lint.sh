#!/usr/bin/env bash
# Proofreads the code that builds and ships the site (`make lint`; CI runs the same script).
# Every check runs even if an earlier one failed, so one run shows all the problems.
set -euo pipefail

cd "$(dirname "$0")/.."
root="$PWD"
failed=()

# check <name> <command...>: run it, remember its name if it fails
check() {
  local name="$1"; shift
  echo "== $name"
  if "$@"; then echo "   ok"; else failed+=("$name"); fi
}

# Every *.vault.yml must be encrypted. Only the first 14 characters are read and nothing from
# the file is printed. Untracked files count too: this should fire before the commit.
vault_guard() {
  local file bad=0
  while IFS= read -r -d '' file; do
    if [[ "$(head -c 14 -- "$file" | tr -d '\0')" != "\$ANSIBLE_VAULT" ]]; then
      echo "   NOT ENCRYPTED: $file (fix: ansible-vault encrypt $file)" >&2
      bad=1
    fi
  done < <(git ls-files -z --cached --others --exclude-standard -- '*.vault.yml')
  return "$bad"
}

# ansible.cfg names a vault password file, and Ansible stops if it is missing (as in CI).
# Lint needs no secret, so it gets a throwaway file with a dummy password instead, on the
# desktop as well: both places then behave the same and the real password is never used.
ansible_lint() (
  dummy="$(mktemp)"
  trap 'rm -f "$dummy"' EXIT
  echo "dummy" > "$dummy"
  cd infra/ansible
  PATH="$root/.bin/lint-venv/bin:$PATH" ANSIBLE_VAULT_PASSWORD_FILE="$dummy" ansible-lint
)

check "vault files are encrypted" vault_guard
check "shellcheck (shell scripts)" .bin/shellcheck scripts/*.sh infra/ansible/roles/*/files/*.sh
# --offline: same answer every time, no token needed; skips the few checks that ask GitHub.
check "zizmor (GitHub workflows)" .bin/zizmor --quiet --offline .github
check "ansible-lint (server roles)" ansible_lint

if (( ${#failed[@]} )); then
  printf 'LINT FAILED: %s\n' "${failed[@]}" >&2
  exit 1
fi
echo "All lint checks passed."
