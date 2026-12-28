#!/usr/bin/env bash
# Update FigCraft to the latest release (or a given version), but only if the
# Linux AppImage asset actually exists in that release.
set -euo pipefail

repo="storytold/figcraft"
nix_file="$(dirname "$0")/../pkgs/figcraft.nix"
version="${1:-}"

if [[ -z "$version" ]]; then
  release_json="$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest")"
  tag="$(jq -r '.tag_name' <<<"$release_json")"
  version="${tag#v}"
else
  version="${version#v}"
  release_json="$(curl -fsSL "https://api.github.com/repos/$repo/releases/tags/v$version")"
fi

asset="figcraft-$version-linux-x86_64.AppImage"
url="https://github.com/$repo/releases/download/v$version/$asset"

if ! jq -e --arg name "$asset" '.assets[] | select(.name == $name)' \
  <<<"$release_json" >/dev/null; then
  echo "figcraft v$version has no Linux AppImage ($asset); not updating." >&2
  exit 1
fi

if ! curl -fsIL "$url" >/dev/null; then
  echo "AppImage URL is not reachable: $url; not updating." >&2
  exit 1
fi

current_version="$(sed -n 's/^[[:space:]]*version = "\(.*\)";/\1/p' "$nix_file")"
if [[ "$current_version" == "$version" ]]; then
  echo "figcraft is already at v$version."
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

echo "Updated figcraft to v$version ($hash)."
