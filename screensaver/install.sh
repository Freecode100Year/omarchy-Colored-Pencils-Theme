#!/bin/bash
# Install (or update) the Colored Pencils screensaver. It replaces Omarchy's
# ASCII screensaver and keeps the same idle timeout; Omarchy's lock screen is
# untouched.
#
#   ./install.sh            install, or update the files and keep the current on/off state
#   ./install.sh --enable   also switch it on if it was switched off
#   ./install.sh --no-start install the files only; switch it on later with
#                           `colored-pencils-screensaver enable`
#
# Everything it changes is backed up first; if any step fails, the previous
# files, settings and Omarchy timeout are put back.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="$HOME/.local/share/colored-pencils-screensaver"
config_dir="$HOME/.config/colored-pencils-screensaver"
config="$config_dir/config.json"
shell_json="$HOME/.config/omarchy/shell.json"
unit_dir="$HOME/.config/systemd/user"
unit=colored-pencils-screensaver.service
bin="$HOME/.local/bin/colored-pencils-screensaver"

mode=auto
case ${1:-} in
  "") ;;
  --enable) mode=enable ;;
  --no-start) mode=files ;;
  -h | --help) sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0 ;;
  *) echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

# ---- Preflight: fail before touching anything ------------------------------
missing=()
for c in qs jq systemctl install; do command -v "$c" >/dev/null || missing+=("$c"); done
if ((${#missing[@]})); then
  echo "Missing: ${missing[*]}" >&2
  echo "Quickshell (qs) and jq come with Omarchy; on plain Arch: sudo pacman -S quickshell jq" >&2
  exit 1
fi
systemctl --user show-environment >/dev/null 2>&1 || { echo "The systemd user session is not reachable (run this from your desktop session)." >&2; exit 1; }
for f in shell.qml background.jpg colored-pencils-screensaver.service colored-pencils-screensaver uninstall.sh; do
  [[ -f $here/$f ]] || { echo "Incomplete download: screensaver/$f is missing." >&2; exit 1; }
done
[[ -d $here/sprites && -d $here/fonts ]] || { echo "Incomplete download: sprites/ or fonts/ is missing." >&2; exit 1; }
if [[ -f $shell_json ]] && ! jq -e . "$shell_json" >/dev/null 2>&1; then
  echo "$shell_json is not valid JSON; fix it first (Omarchy would not read it either)." >&2
  exit 1
fi
command -v curl >/dev/null || echo "Note: curl is not installed, so the weather row stays hidden."

# ---- Backups and rollback ------------------------------------------------------
backup="$(mktemp -d "${TMPDIR:-/tmp}/colored-pencils-screensaver-backup.XXXXXX")"
was_enabled=$(systemctl --user is-enabled "$unit" 2>/dev/null || true)
was_active=$(systemctl --user is-active "$unit" 2>/dev/null || true)
[[ -d $dest ]] && cp -a "$dest" "$backup/app"
[[ -f $config ]] && cp -a "$config" "$backup/config.json"
[[ -f $shell_json ]] && cp -a "$shell_json" "$backup/shell.json"
[[ -f $unit_dir/$unit ]] && cp -a "$unit_dir/$unit" "$backup/$unit"
[[ -f $bin ]] && cp -a "$bin" "$backup/bin"

rollback() {
  echo "Install failed; putting everything back as it was." >&2
  systemctl --user stop "$unit" 2>/dev/null || true
  rm -rf "$dest"
  [[ -d $backup/app ]] && cp -a "$backup/app" "$dest"
  if [[ -f $backup/config.json ]]; then cp -a "$backup/config.json" "$config"; else rm -f "$config"; fi
  [[ -f $backup/shell.json ]] && cp -a "$backup/shell.json" "$shell_json"
  if [[ -f $backup/$unit ]]; then cp -a "$backup/$unit" "$unit_dir/$unit"; else rm -f "$unit_dir/$unit"; fi
  if [[ -f $backup/bin ]]; then cp -a "$backup/bin" "$bin"; else rm -f "$bin"; fi
  systemctl --user daemon-reload 2>/dev/null || true
  [[ $was_enabled == enabled ]] && systemctl --user enable "$unit" 2>/dev/null || true
  [[ $was_active == active ]] && systemctl --user start "$unit" 2>/dev/null || true
  echo "Backup kept in $backup" >&2
}
trap rollback ERR

# ---- Install ---------------------------------------------------------------------
# Stop a running copy first: Quickshell reloads on file changes and would
# otherwise load the files half-copied.
systemctl --user stop "$unit" 2>/dev/null || true

mkdir -p "$dest" "$config_dir" "$unit_dir" "$(dirname "$bin")"
rm -rf "$dest/sprites" "$dest/fonts"
install -m 644 "$here/shell.qml" "$here/background.jpg" "$dest/"
install -m 755 "$here/uninstall.sh" "$dest/"
cp -r "$here/sprites" "$here/fonts" "$dest/"
install -m 755 "$here/colored-pencils-screensaver" "$bin"
install -m 644 "$here/$unit" "$unit_dir/"

# Settings: keep everything already there, only fill in what is missing.
[[ -s $config ]] && jq -e 'type == "object"' "$config" >/dev/null 2>&1 || echo '{}' >"$config"

# A reinstall keeps the user's choice: if it was installed and switched off
# (for example by a plugin that turns screensavers off), it stays off.
start=true
[[ $mode == files ]] && start=false
[[ $mode == auto && -f $backup/$unit && $was_enabled != enabled ]] && start=false

if $start && [[ -f $shell_json ]]; then
  # Take over Omarchy's timeout, then switch Omarchy's own off so the two
  # never draw at once. The previous value is kept for disable/uninstall.
  previous=$(jq -r '.idle.screensaver // empty' "$shell_json")
  tmp=$(mktemp "$config.XXXXXX")
  jq --arg p "$previous" '
    (if ($p != "" and $p != "0" and (has("omarchyScreensaver") | not)) then .omarchyScreensaver = ($p | tonumber) else . end)
    | (if has("timeout") then . else .timeout = ((.omarchyScreensaver // 150)) end)' "$config" >"$tmp"
  mv "$tmp" "$config"
  tmp=$(mktemp "$shell_json.XXXXXX")
  jq '.idle.screensaver = 0' "$shell_json" >"$tmp"
  mv "$tmp" "$shell_json"
fi

systemctl --user daemon-reload
if $start; then
  systemctl --user enable --now "$unit"
fi

trap - ERR
rm -rf "$backup"

timeout=$(jq -r '.timeout // 150' "$config")
if $start; then
  echo "Colored Pencils screensaver installed: it appears after ${timeout}s of inactivity."
else
  echo "Colored Pencils screensaver files installed; it is switched off."
  echo "Switch it on with: colored-pencils-screensaver enable"
fi
echo "Preview:  colored-pencils-screensaver preview"
echo "Settings: colored-pencils-screensaver keys / set <key> <value>"
case :$PATH: in *":$HOME/.local/bin:"*) ;; *) echo "Note: add ~/.local/bin to PATH to use the colored-pencils-screensaver command." ;; esac
