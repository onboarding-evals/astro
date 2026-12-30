#!/usr/bin/env bash
# Source this file to move to a copy of the checkout at a short path, put Node.js ($NODE_VERSION)
# and the repository's pnpm version on PATH, and install dependencies. Works on Linux, macOS and
# Windows (Git Bash) agents.
#
# NODE_VERSION is either exact ("22.23.4") or a major ("24"), which resolves to its latest release.
# Set SKIP_INSTALL=1 to stop before `pnpm install`, or WINDOWS_CRLF=1 to check out CRLF line endings
# on Windows instead of LF.
set -euo pipefail

# The agent's checkout path is so long that files created by tests exceed OS path limits: 260
# characters for Windows paths, about 104 for the Unix sockets that VS Code creates.
autocrlf=false
case "$(uname -s)" in
  Linux | Darwin) work_dir="$HOME/astro" ;;
  *)
    work_dir=/d/astro
    if [[ -n "${WINDOWS_CRLF:-}" ]]; then autocrlf=true; fi
    ;;
esac
git clone --quiet --config core.autocrlf="$autocrlf" . "$work_dir"
cd "$work_dir"

sha256() {
  if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

case "$(uname -s)" in
  Linux) node_archive=linux-x64.tar.xz ;;
  Darwin) node_archive=darwin-arm64.tar.gz ;;
  *) node_archive=win-x64.zip ;;
esac

echo "--- :node: Install Node.js $NODE_VERSION"
tools_dir="$(mktemp -d)"
case "$NODE_VERSION" in
  *.*) node_url="https://nodejs.org/dist/v$NODE_VERSION" ;;
  *) node_url="https://nodejs.org/dist/latest-v$NODE_VERSION.x" ;;
esac
read -r node_sha node_file < <(curl -fsSL --retry 5 "$node_url/SHASUMS256.txt" | grep -- "-$node_archive\$")
curl -fsSL --retry 5 -o "$tools_dir/$node_file" "$node_url/$node_file"
[[ "$(sha256 "$tools_dir/$node_file")" == "$node_sha" ]] || { echo "Checksum mismatch: $node_file" >&2; exit 1; }

if [[ "$node_file" == *.zip ]]; then
  unzip -q "$tools_dir/$node_file" -d "$tools_dir"
  node_dir="$tools_dir/${node_file%.zip}"
  export PATH="$node_dir:$PATH"
else
  tar -xf "$tools_dir/$node_file" -C "$tools_dir"
  node_dir="$tools_dir/${node_file%.tar.*}"
  export PATH="$node_dir/bin:$PATH"
fi

pnpm_version="$(node -p "require('./package.json').packageManager.split('@')[1].split('+')[0]")"
npm install --global --prefix "$node_dir" --no-audit --no-fund "pnpm@$pnpm_version"
echo "node $(node --version), pnpm $(pnpm --version)"

if [[ -z "${SKIP_INSTALL:-}" ]]; then
  echo "--- :pnpm: Install dependencies"
  pnpm install
fi
