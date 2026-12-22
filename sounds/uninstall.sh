#!/bin/bash
# Remove the Colored Pencils startup and shutdown sounds and their settings.
set -euo pipefail

unit=colored-pencils-sounds.service
systemctl --user disable --now "$unit" 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/$unit" "$HOME/.local/bin/colored-pencils-sounds" "$HOME/.config/colored-pencils-sounds.conf"
rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/colored-pencils-sounds"
systemctl --user daemon-reload 2>/dev/null || true
echo "Colored Pencils sounds removed."
