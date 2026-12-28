#!/usr/bin/env bash
# Set up a Docker sandbox (Linux) to run the scripts and check Hugo builds.
# Not for macOS, where Hugo and uv come from Homebrew.
#
#   bash scripts/sandbox_setup.sh
#
# Safe to rerun. To update Hugo, change HUGO_VERSION and run it again.
set -euo pipefail

HUGO_VERSION=0.173.2

if [[ "$(uname -s)" != Linux || ! -f /etc/sandbox-persistent.sh ]]; then
    echo "This is only for the Docker sandbox." >&2
    exit 1
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
env_file=/etc/sandbox-persistent.sh
bin="$HOME/.local/bin"

# Keep the Linux Python environment out of the repo: scripts/.venv is the Mac's.
export UV_PROJECT_ENVIRONMENT="$HOME/.venvs/backpage"
line="export UV_PROJECT_ENVIRONMENT=$UV_PROJECT_ENVIRONMENT"
grep -qxF "$line" "$env_file" || echo "$line" >> "$env_file"
uv sync --locked --project "$root/scripts"

# Hugo, from the official release, checked against its published checksum.
if [[ "$("$bin/hugo" version 2>/dev/null || true)" != "hugo v$HUGO_VERSION"[-+\ ]* ]]; then
    case "$(uname -m)" in
        aarch64 | arm64) arch=arm64 ;;
        x86_64) arch=amd64 ;;
        *) echo "No Hugo build for $(uname -m)" >&2; exit 1 ;;
    esac
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    url="https://github.com/gohugoio/hugo/releases/download/v$HUGO_VERSION"
    archive="hugo_extended_${HUGO_VERSION}_linux-$arch.tar.gz"
    curl -fsSL -o "$tmp/$archive" "$url/$archive"
    curl -fsSL -o "$tmp/checksums.txt" "$url/hugo_${HUGO_VERSION}_checksums.txt"
    (cd "$tmp" && grep "  $archive\$" checksums.txt | sha256sum -c -)
    tar -xzf "$tmp/$archive" -C "$tmp" hugo
    mkdir -p "$bin"
    install -m 755 "$tmp/hugo" "$bin/hugo"
fi

"$bin/hugo" version
uv run --project "$root/scripts" python --version
