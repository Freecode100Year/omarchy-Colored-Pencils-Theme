#!/bin/bash
# Remove the Colored Pencils extras: the marked blocks in ~/.bashrc and the
# tmux config, the env.d file, the theme-set hook and the bat themes.
# Lists what it removes and asks first in a terminal; -y skips the question.
set -euo pipefail
dir="$HOME/.local/share/colored-pencils-extras"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
envd="$config_home/uwsm/env.d/60-colored-pencils-extras"
hook="$config_home/omarchy/hooks/theme-set.d/50-colored-pencils-extras"
begin="# >>> colored-pencils-extras >>>"
end="# <<< colored-pencils-extras <<<"
bat_dir=""
command -v bat >/dev/null && bat_dir="$(bat --config-dir)/themes"

blocks=()
for f in "$HOME/.bashrc" "$config_home/tmux/tmux.conf" "$HOME/.tmux.conf"; do
  [[ -f $f ]] && grep -qxF -- "$begin" "$f" && blocks+=("$f")
done
echo "This removes:"
for p in "$dir" "$envd" "$hook" "${bat_dir:+$bat_dir/Colored Pencils.tmTheme}" "${bat_dir:+$bat_dir/Colored Pencils Night.tmTheme}"; do
  [[ -n $p && -e $p ]] && echo "  $p"
done
for f in "${blocks[@]}"; do echo "  the colored-pencils-extras block in $f"; done
if [[ ${1:-} != -y && ${1:-} != --yes && -t 0 ]]; then
  read -r -p "Continue? [y/N] " answer
  [[ ${answer,,} == y || ${answer,,} == yes ]] || { echo "Nothing removed."; exit 0; }
fi

for f in "${blocks[@]}"; do
  cp -a "$f" "$f.bak.$(date +%s)"
  tmp=$(mktemp)
  awk -v b="$begin" -v e="$end" '$0==b{skip=1} !skip{print} $0==e{skip=0}' "$f" >"$tmp"
  cat "$tmp" >"$f"
  rm -f "$tmp"
done
rm -rf "$dir"
rm -f "$envd" "$hook"
if [[ -n $bat_dir ]]; then
  rm -f "$bat_dir/Colored Pencils.tmTheme" "$bat_dir/Colored Pencils Night.tmTheme"
  bat cache --build >/dev/null 2>&1 || true
fi
# Running tmux servers go back to the config without the block.
if command -v tmux >/dev/null; then
  conf="$config_home/tmux/tmux.conf"; [[ -f $conf ]] || conf="$HOME/.tmux.conf"
  for sock in "${TMUX_TMPDIR:-/tmp}/tmux-$(id -u)"/*; do [[ -S $sock ]] && tmux -S "$sock" source-file "$conf" 2>/dev/null; done
fi
echo "Colored Pencils extras removed. New terminals use the defaults again; programs started from the menu after the next login."
