#!/usr/bin/env bash
# Source this file, after setup.sh, to build all packages. It restores the Turbo cache uploaded by
# the "Build" step, so only packages missing from that cache are rebuilt.
set -euo pipefail

echo "--- :turborepo: Build packages"
buildkite-agent artifact download turbo-cache.tgz . --step build
tar -xzf turbo-cache.tgz
rm turbo-cache.tgz
pnpm run build
