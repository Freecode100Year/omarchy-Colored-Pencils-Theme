#!/bin/bash
# Remove the Colored Pencils screensaver and give Omarchy's screensaver back
# its previous timeout.
set -euo pipefail

config="$HOME/.config/colored-pencils-screensaver/config.json"
shell_json="$HOME/.config/omarchy/shell.json"

systemctl --user disable --now colored-pencils-screensaver.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/colored-pencils-screensaver.service"
systemctl --user daemon-reload

if [[ -f $config && -f $shell_json ]]; then
  previous=$(jq -r '.omarchyScreensaver // .timeout // 150' "$config")
  tmp=$(mktemp "$shell_json.XXXXXX")
  jq --argjson t "$previous" '.idle.screensaver = $t' "$shell_json" >"$tmp" && mv "$tmp" "$shell_json"
fi

rm -rf "$HOME/.local/share/colored-pencils-screensaver" "$HOME/.config/colored-pencils-screensaver" \
  "$HOME/.cache/colored-pencils-screensaver"
echo "Colored Pencils screensaver removed; Omarchy's screensaver is back on."
