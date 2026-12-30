#!/usr/bin/env bash
set -euo pipefail

source .buildkite/scripts/setup.sh

echo "+++ :biome: Biome"
pnpm exec biome ci --formatter-enabled=false --enforce-assist=false

echo "--- :turborepo: Build packages"
pnpm run build

echo "+++ :eslint: Knip and ESLint"
pnpm run lint:ci

echo "+++ :npm: Publint"
pnpm run publint

echo "+++ :typescript: Type check"
pnpm run typecheck
