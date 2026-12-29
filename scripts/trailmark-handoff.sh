#!/usr/bin/env bash
# Read the handoff without generating a SessionStart event or changing memory.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
version=$(codex plugin list --marketplace trailmark-codex --json |
  jq -r '.installed[] | select(.pluginId == "trailmark-codex@trailmark-codex" and .enabled) | .version')
if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Trailmark fallback unavailable: no enabled release." >&2
  exit 1
fi
launcher="${CODEX_HOME:-$HOME/.codex}/plugins/cache/trailmark-codex/trailmark-codex/$version/scripts/trailmark.js"

# Cloud can mount this repo under its owner as well as directly under /workspace.
# Prefer the current checkout's setup. Only reuse the original key for this repo.
location=$(node "$launcher" dir --json)
if [[ $PWD == /workspace/cptjamestiberiouskirk-pixel/Xcom-Strike-Force ]] &&
   [[ $(git remote get-url origin) == https://github.com/cptjamestiberiouskirk-pixel/Xcom-Strike-Force.git ]] &&
   jq -e '.method == "formula-unverified" and (.exists | not)' <<<"$location" >/dev/null; then
  export CLAUDE_CODE_PROJECT_DIR_NAME=-workspace-Xcom-Strike-Force
  location=$(node "$launcher" dir --json)
fi

if ! jq -e '.enabled' <<<"$location" >/dev/null; then
  echo "Trailmark fallback unavailable: no memory configured for this repo." >&2
  exit 1
fi
handoff=$(node "$launcher" handoff)
if [[ -z $handoff ]] || grep -Fxq NO_HANDOFF <<<"$handoff"; then
  echo "Trailmark fallback unavailable: no saved handoff." >&2
  exit 1
fi
printf '%s\n' 'Trailmark source: read-only repository fallback' "$handoff"
