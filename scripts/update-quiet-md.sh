#!/usr/bin/env bash
# Update Quiet to the latest release (or a given version), but only if the
# Linux AppImage asset actually exists in that release.
set -euo pipefail

repo="s1dashu/quiet-md"
nix_file="$(dirname "$0")/../pkgs/quiet-md.nix"
version="${1:-}"

if [[ -z "$version" ]]; then
  release_json="$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest")"
  tag="$(jq -r '.tag_name' <<<"$release_json")"
  version="${tag#v}"
else
  version="${version#v}"
  release_json="$(curl -fsSL "https://api.github.com/repos/$repo/releases/tags/v$version")"
fi

asset="quiet-md-$version-x86_64.AppImage"
url="https://github.com/$repo/releases/download/v$version/$asset"

if ! jq -e --arg name "$asset" '.assets[] | select(.name == $name)' \
  <<<"$release_json" >/dev/null; then
  echo "quiet-md v$version has no Linux AppImage ($asset); not updating." >&2
  exit 1
fi

if ! curl -fsIL "$url" >/dev/null; then
  echo "AppImage URL is not reachable: $url; not updating." >&2
  exit 1
fi

current_version="$(sed -n 's/^[[:space:]]*version = "\(.*\)";/\1/p' "$nix_file")"
if [[ "$current_version" == "$version" ]]; then
  echo "quiet-md is already at v$version."
  exit 0
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
curl -fsSL "$url" -o "$tmp"
hash="$(nix hash file --type sha256 --sri "$tmp")"

sed -i \
  -e "s/^[[:space:]]*version = \".*\";/  version = \"$version\";/" \
  -e "s/^[[:space:]]*hash = \"sha256-.*\";/    hash = \"$hash\";/" \
  "$nix_file"

echo "Updated quiet-md to v$version ($hash)."
