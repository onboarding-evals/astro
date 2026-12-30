#!/usr/bin/env bash
# Usage: test.sh <astro|integrations>
set -euo pipefail

suite="$1"
source .buildkite/scripts/setup.sh

if [[ "$suite" == integrations ]]; then
  # Same pin as .github/workflows/ci.yml: later versions break the Netlify edge functions dev server.
  deno_version=2.9.5
  case "$(uname -s)" in
    Linux) deno_target=x86_64-unknown-linux-gnu ;;
    Darwin) deno_target=aarch64-apple-darwin ;;
    *) deno_target=x86_64-pc-windows-msvc ;;
  esac
  echo "--- :deno: Install Deno $deno_version"
  curl -fsSL --retry 5 -o "$tools_dir/deno.zip" \
    "https://github.com/denoland/deno/releases/download/v$deno_version/deno-$deno_target.zip"
  unzip -q "$tools_dir/deno.zip" -d "$tools_dir/deno"
  export PATH="$tools_dir/deno:$PATH"
  deno --version
fi

echo "--- :turborepo: Build packages"
pnpm run build

echo "+++ :test_tube: Test $suite"
pnpm run "test:$suite"
