#!/bin/bash
# Remove the Colored Pencils screensaver and give Omarchy's screensaver back
# its previous timeout. Lists what it removes and asks first when run in a
# terminal; -y skips the question.
set -euo pipefail

dest="$HOME/.local/share/colored-pencils-screensaver"
config_dir="$HOME/.config/colored-pencils-screensaver"
config="$config_dir/config.json"
cache="$HOME/.cache/colored-pencils-screensaver"
shell_json="$HOME/.config/omarchy/shell.json"
unit=colored-pencils-screensaver.service
unit_file="$HOME/.config/systemd/user/$unit"
bin="$HOME/.local/bin/colored-pencils-screensaver"

yes=false
[[ ${1:-} == -y || ${1:-} == --yes ]] && yes=true

previous=150
if [[ -f $config ]] && command -v jq >/dev/null; then
  previous=$(jq -r '.omarchyScreensaver // .timeout // 150' "$config" 2>/dev/null || echo 150)
fi

echo "This removes:"
for p in "$unit_file" "$dest" "$config_dir" "$cache" "$bin"; do
  [[ -e $p ]] && echo "  $p"
done
[[ -f $shell_json ]] && echo "and sets Omarchy's own screensaver back to ${previous}s in $shell_json"
if ! $yes && [[ -t 0 ]]; then
  read -r -p "Continue? [y/N] " answer
  [[ ${answer,,} == y || ${answer,,} == yes ]] || { echo "Nothing removed."; exit 0; }
fi

systemctl --user disable --now "$unit" 2>/dev/null || true
rm -f "$unit_file"
systemctl --user daemon-reload 2>/dev/null || true

if [[ -f $shell_json ]] && command -v jq >/dev/null; then
  cp -a "$shell_json" "$shell_json.bak.$(date +%s)"
  tmp=$(mktemp "$shell_json.XXXXXX")
  if jq --argjson t "$previous" '.idle.screensaver = $t' "$shell_json" >"$tmp"; then mv "$tmp" "$shell_json"; else rm -f "$tmp"; fi
fi

rm -rf "$dest" "$config_dir" "$cache"
rm -f "$bin"
echo "Colored Pencils screensaver removed; Omarchy's screensaver is back on (${previous}s)."
