#!/usr/bin/env bash
# Update every custom package under pkgs/ using its matching
# scripts/update-<package>.sh script.
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "$script_dir/.." && pwd)"

failed=()

for nix_file in "$repo_root"/pkgs/*.nix; do
  [[ -e "$nix_file" ]] || continue

  package="$(basename "$nix_file" .nix)"
  updater="$repo_root/scripts/update-$package.sh"

  if [[ ! -f "$updater" ]]; then
    echo "==> $package: no updater found ($updater), skipping"
    continue
  fi

  echo
  echo "==> Updating $package"
  if [[ -x "$updater" ]]; then
    "$updater" || failed+=("$package")
  else
    bash "$updater" || failed+=("$package")
  fi
done

if (( ${#failed[@]} > 0 )); then
  echo
  echo "Failed to update: ${failed[*]}" >&2
  exit 1
fi

echo
echo "All custom packages are up to date."
