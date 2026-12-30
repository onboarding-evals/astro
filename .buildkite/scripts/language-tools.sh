#!/usr/bin/env bash
set -euo pipefail

# The language server tests expect CRLF fixtures on Windows.
WINDOWS_CRLF=1 source .buildkite/scripts/setup.sh

echo "--- :turborepo: Build packages"
pnpm run build

if [[ "$(uname -s)" != Linux ]]; then
  echo "+++ :vscode: Test language tools"
  pnpm run test:language-tools
  exit
fi

echo "--- :linux: Install Xvfb and VS Code libraries"
sudo apt-get update -qq
sudo apt-get install -y -qq xvfb xauth libgtk-3-0t64 libnss3 libasound2t64 libgbm1 libxkbfile1 libsecret-1-0

echo "+++ :astro: Test language server and astro check"
pnpm run test:language-tools:no-vs

echo "+++ :vscode: Test VS Code extension"
(cd packages/language-tools/vscode && xvfb-run -a pnpm test)

echo "+++ :typescript: Test TypeScript plugin"
(cd packages/language-tools/ts-plugin && xvfb-run -a pnpm test)
