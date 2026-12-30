#!/usr/bin/env bash
set -euo pipefail

source .buildkite/scripts/setup.sh

echo "--- :turborepo: Build packages"
pnpm run build

echo "--- :playwright: Install browsers"
pnpm -C packages/astro exec playwright install --with-deps chrome firefox

echo "+++ :playwright: E2E tests"
pnpm run test:e2e
