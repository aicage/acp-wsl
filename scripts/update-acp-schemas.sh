#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
versions="$root/.github/versions/acp-schema.yml"
v1="$(awk '$1 == "v1:" { print $2 }' "$versions")"
v2="$(awk '$1 == "v2:" { print $2 }' "$versions")"

if [[ -z "$v1" || -z "$v2" ]]; then
  echo "Missing ACP schema version in $versions" >&2
  exit 1
fi

temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT
release_url="https://github.com/agentclientprotocol/agent-client-protocol/releases/download"

echo "ACP v1: schema-v$v1"
echo "ACP v2: schema-v$v2"
curl --fail --location --retry 3 --output "$temp_dir/v1.json" \
  "$release_url/schema-v$v1/schema.json"
curl --fail --location --retry 3 --output "$temp_dir/v2.json" \
  "$release_url/schema-v$v2/schema.unstable.json"

cp "$temp_dir/v1.json" "$root/internal/transform/acpschema/v1.json"
cp "$temp_dir/v2.json" "$root/internal/transform/acpschema/v2.json"
