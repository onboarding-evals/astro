#!/usr/bin/env bash
set -euo pipefail

SKIP_INSTALL=1 source .buildkite/scripts/setup.sh

echo "--- :git: Clone withastro/docs"
# Docs for the `next` branch live on the `v7` branch.
docs_ref=main
if [[ "$BUILDKITE_BRANCH" == next || "${BUILDKITE_PULL_REQUEST_BASE_BRANCH:-}" == next ]]; then
  docs_ref=v7
fi
git clone --quiet --depth 1 --config core.autocrlf=false --branch "$docs_ref" \
  https://github.com/withastro/docs.git smoke/docs
git -C smoke/docs log -1 --format='withastro/docs at %H'
# Only the English and Korean translations are built.
find smoke/docs/src/content/docs -mindepth 1 -maxdepth 1 -type d ! -name en ! -name ko -exec rm -rf {} +

echo "--- :pnpm: Install dependencies"
pnpm install --no-frozen-lockfile

echo "--- :turborepo: Build packages"
pnpm run build

echo "+++ :fire: Smoke tests"
SKIP_OG=true PUBLIC_TWO_LANG=true pnpm run test:smoke
