#!/usr/bin/env bash
set -euo pipefail

org=radomir-dev
ruleset="$(cd "$(dirname "$0")" && pwd)/main.json"

repos=("$@")
if [ ${#repos[@]} -eq 0 ]; then
  mapfile -t repos < <(
    gh repo list "$org" --limit 200 --json name,isArchived \
      --jq '.[] | select(.isArchived | not) | .name'
  )
fi

for repo in "${repos[@]}"; do
  id="$(gh api "repos/$org/$repo/rulesets" --jq '.[] | select(.name == "main") | .id')"
  if [ -n "$id" ]; then
    gh api -X PUT "repos/$org/$repo/rulesets/$id" --input "$ruleset" --jq '.name' >/dev/null
    echo "$org/$repo: ruleset main updated"
  else
    gh api -X POST "repos/$org/$repo/rulesets" --input "$ruleset" --jq '.name' >/dev/null
    echo "$org/$repo: ruleset main created"
  fi
done
