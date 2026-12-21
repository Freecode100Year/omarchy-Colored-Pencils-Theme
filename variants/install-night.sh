#!/bin/bash
# Install Colored Pencils Night, the dark variant: the same artwork redrawn on
# deep indigo paper, with the pencil pink, sky blue and violet as accents.
# It goes in ~/.config/omarchy/themes/colored-pencils-night next to the light
# theme, and shows up in the theme picker as "Colored Pencils Night".
#
#   ./install-night.sh             install and switch to it
#   ./install-night.sh --no-apply  install only; pick it later in the theme menu
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$here/colored-pencils-night"
dest="$HOME/.config/omarchy/themes/colored-pencils-night"
apply=true
case ${1:-} in
  "") ;;
  --no-apply) apply=false ;;
  -h | --help) sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0 ;;
  *) echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

[[ -f $src/colors.toml ]] && compgen -G "$src/backgrounds/*.jpg" >/dev/null || { echo "Incomplete download: $src is missing files." >&2; exit 1; }
[[ -d $HOME/.config/omarchy ]] || { echo "This is not an Omarchy system (~/.config/omarchy is missing)." >&2; exit 1; }

# Copy into a temporary directory first, then swap it in, so a failed copy
# never leaves a half-installed theme behind.
tmp="$(mktemp -d "$HOME/.config/omarchy/themes/.colored-pencils-night.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
cp -r "$src/." "$tmp/"
rm -rf "$dest"
mv "$tmp" "$dest"
trap - EXIT

if $apply && command -v omarchy-theme-set >/dev/null; then
  omarchy-theme-set colored-pencils-night
  echo "Colored Pencils Night installed and applied."
else
  echo "Colored Pencils Night installed. Switch to it with: omarchy theme set \"Colored Pencils Night\""
fi
