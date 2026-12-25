#!/usr/bin/env bash
# Downloads the pinned Hugo (and later Pagefind) binaries into ./.bin
# With --with-lint: also the tools `make lint` needs (shellcheck, zizmor, ansible-lint).
# Why not `dnf install hugo`? Fedora's package can lag behind or jump ahead of the
# version CI uses. Pinning one version everywhere means "works on my machine" = "works in CI".
# Every archive is checked against the SHA-256 pinned in versions.env before it is unpacked
# (ADR 0006), so a corrupted or swapped download never runs.
set -euo pipefail

cd "$(dirname "$0")/.."
# shellcheck disable=SC1091
source versions.env

BIN_DIR=".bin"
mkdir -p "$BIN_DIR"

arch="$(uname -m)"
case "$arch" in
  x86_64)  hugo_arch="amd64"; pf_arch="x86_64"
           hugo_sha="$HUGO_SHA256_AMD64"; pf_sha="$PAGEFIND_SHA256_X86_64"
           sc_sha="$SHELLCHECK_SHA256_X86_64"; zz_sha="$ZIZMOR_SHA256_X86_64" ;;
  aarch64) hugo_arch="arm64"; pf_arch="aarch64"
           hugo_sha="$HUGO_SHA256_ARM64"; pf_sha="$PAGEFIND_SHA256_AARCH64"
           sc_sha="$SHELLCHECK_SHA256_AARCH64"; zz_sha="$ZIZMOR_SHA256_AARCH64" ;;
  *) echo "Unsupported architecture: $arch" >&2; exit 1 ;;
esac

# install_verified <url> <expected-sha256> <file-inside-archive> [extra tar options]
# Download to a temp file, refuse it unless the hash matches, then unpack one file into .bin
install_verified() {
  local url="$1" expected="$2" member="$3" tmp actual
  shift 3
  tmp="$(mktemp)"
  curl -fsSL -o "$tmp" "$url"
  actual="$(sha256sum "$tmp" | cut -d' ' -f1)"
  if [[ "$actual" != "$expected" ]]; then
    rm -f "$tmp"
    echo "CHECKSUM MISMATCH for $url" >&2
    echo "  expected (versions.env): $expected" >&2
    echo "  got (downloaded file):   $actual" >&2
    exit 1
  fi
  echo "  sha256 OK: $actual"
  tar -xzf "$tmp" -C "$BIN_DIR" "$@" "$member"
  rm -f "$tmp"
}

if [[ -x "$BIN_DIR/hugo" ]] && [[ "$("$BIN_DIR/hugo" version)" == *"v${HUGO_VERSION}-"* ]]; then
  echo "hugo v${HUGO_VERSION} already installed"
else
  echo "Installing hugo v${HUGO_VERSION}..."
  install_verified \
    "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_${HUGO_VERSION}_linux-${hugo_arch}.tar.gz" \
    "$hugo_sha" hugo
fi

if [[ "${1:-}" == "--with-pagefind" ]]; then
  echo "Installing pagefind v${PAGEFIND_VERSION}..."
  install_verified \
    "https://github.com/Pagefind/pagefind/releases/download/v${PAGEFIND_VERSION}/pagefind-v${PAGEFIND_VERSION}-${pf_arch}-unknown-linux-musl.tar.gz" \
    "$pf_sha" pagefind
fi

if [[ "${1:-}" == "--with-lint" ]]; then
  if [[ -x "$BIN_DIR/shellcheck" && "$("$BIN_DIR/shellcheck" --version)" == *"version: ${SHELLCHECK_VERSION}"* ]]; then
    echo "shellcheck v${SHELLCHECK_VERSION} already installed"
  else
    echo "Installing shellcheck v${SHELLCHECK_VERSION}..."
    # --strip-components=1: this archive keeps the program in a folder; drop the folder
    install_verified \
      "https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VERSION}/shellcheck-v${SHELLCHECK_VERSION}.linux.${arch}.tar.gz" \
      "$sc_sha" "shellcheck-v${SHELLCHECK_VERSION}/shellcheck" --strip-components=1
  fi

  if [[ -x "$BIN_DIR/zizmor" && "$("$BIN_DIR/zizmor" --version)" == "zizmor ${ZIZMOR_VERSION}" ]]; then
    echo "zizmor v${ZIZMOR_VERSION} already installed"
  else
    echo "Installing zizmor v${ZIZMOR_VERSION}..."
    install_verified \
      "https://github.com/zizmorcore/zizmor/releases/download/v${ZIZMOR_VERSION}/zizmor-${arch}-unknown-linux-gnu.tar.gz" \
      "$zz_sha" zizmor
  fi

  # ansible-lint is a Python program with ~30 dependencies, so it gets its own private folder
  # (a "venv") that cannot disturb the system's Python. --require-hashes: pip refuses any
  # package whose SHA-256 is not in the lock file (the same idea as versions.env).
  # The stamp records what the venv was built from; if that changes, it is rebuilt.
  venv="$BIN_DIR/lint-venv"
  stamp="$(python3 --version; sha256sum scripts/lint/requirements.txt infra/ansible/requirements.yml)"
  if [[ -f "$venv/stamp" && "$(<"$venv/stamp")" == "$stamp" ]]; then
    echo "ansible-lint already installed"
  else
    echo "Installing ansible-lint..."
    python3 -m venv --clear "$venv"
    "$venv/bin/pip" install --quiet --disable-pip-version-check \
      --require-hashes --only-binary :all: -r scripts/lint/requirements.txt
    # The roles use modules from these collections; without them lint reports unknown modules.
    PATH="$PWD/$venv/bin:$PATH" make ansible-deps
    echo "$stamp" > "$venv/stamp"
  fi
fi

"$BIN_DIR/hugo" version
