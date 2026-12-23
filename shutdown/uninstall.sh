#!/bin/bash
# Remove the Colored Pencils shutdown animation. Omarchy's own shutdown screen stays.
set -euo pipefail

id=colored-pencils.shutdown
omarchy-plugin-disable "$id" >/dev/null 2>&1 || true
rm -rf "$HOME/.config/omarchy/plugins/$id"
omarchy-shell -q shell rescanPlugins || true
echo "Colored Pencils shutdown animation removed."
