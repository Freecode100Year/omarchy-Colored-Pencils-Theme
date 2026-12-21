#!/bin/bash
# Install the Colored Pencils extras: colors for fzf, lazygit, tmux and bat,
# the programs Omarchy leaves on their own defaults. They follow the theme:
# light colors under Colored Pencils, night colors under Colored Pencils
# Night, and nothing at all under any other theme (an Omarchy theme-set hook
# switches them).
#
#   ./install.sh                  every extra whose program is installed
#   ./install.sh fzf tmux         only these (fzf, lazygit, tmux, bat)
#   ./install.sh --list           show what is available and what is installed
#
# Files it edits get a .bak.<time> copy first and a marked block that
# ./uninstall.sh removes again. A failure halfway puts every file back.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dir="$HOME/.local/share/colored-pencils-extras"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
bashrc="$HOME/.bashrc"
envd="$config_home/uwsm/env.d/60-colored-pencils-extras"
hook="$config_home/omarchy/hooks/theme-set.d/50-colored-pencils-extras"
tmux_conf="$config_home/tmux/tmux.conf"
begin="# >>> colored-pencils-extras >>>"
end="# <<< colored-pencils-extras <<<"
all=(fzf lazygit tmux bat)

installed() { [[ -f $dir/items ]] && grep -qx "$1" "$dir/items"; }
file_for() { case $1 in fzf) echo fzf.colors ;; lazygit) echo lazygit.yml ;; tmux) echo tmux.conf ;; bat) echo bat.tmTheme ;; esac; }

if [[ ${1:-} == --list ]]; then
  for i in "${all[@]}"; do
    printf '%-8s %-14s %s\n' "$i" "$(command -v "$i" >/dev/null && echo available || echo "not installed")" "$(installed "$i" && echo "(extra installed)" || true)"
  done
  exit 0
fi
[[ ${1:-} == -h || ${1:-} == --help ]] && { sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0; }

# ---- Preflight ---------------------------------------------------------------
want=("$@")
((${#want[@]})) || for i in "${all[@]}"; do command -v "$i" >/dev/null && want+=("$i"); done
((${#want[@]})) || { echo "None of fzf, lazygit, tmux or bat is installed; nothing to do."; exit 0; }
for i in "${want[@]}"; do
  [[ " ${all[*]} " == *" $i "* ]] || { echo "Unknown extra '$i' (choose from: ${all[*]})" >&2; exit 2; }
  command -v "$i" >/dev/null || { echo "$i is not installed." >&2; exit 1; }
  for v in light night; do
    [[ -f $here/$v/$(file_for "$i") ]] || { echo "Incomplete download: extras/$v/$(file_for "$i") is missing." >&2; exit 1; }
  done
done
if [[ " ${want[*]} " == *" fzf "* && -n ${FZF_DEFAULT_OPTS_FILE:-} && $FZF_DEFAULT_OPTS_FILE != "$dir/current/fzf.colors" ]]; then
  echo "Note: FZF_DEFAULT_OPTS_FILE is already set ($FZF_DEFAULT_OPTS_FILE); the extra replaces it in new shells."
fi
if [[ " ${want[*]} " == *" fzf "* ]]; then
  fzf_minor=$(fzf --version | sed -E 's/^0\.([0-9]+).*/\1/')
  [[ $fzf_minor =~ ^[0-9]+$ && $fzf_minor -ge 47 ]] || { echo "fzf 0.47 or newer is needed (FZF_DEFAULT_OPTS_FILE)." >&2; exit 1; }
fi

# ---- Backups and rollback ---------------------------------------------------------
stamp=$(date +%s)
backup="$(mktemp -d "${TMPDIR:-/tmp}/colored-pencils-extras-backup.XXXXXX")"
for f in "$bashrc" "$envd" "$hook" "$tmux_conf"; do
  [[ -f $f ]] && cp -a "$f" "$backup/$(echo "$f" | tr / _)"
done
[[ -d $dir ]] && cp -a "$dir" "$backup/dir"
rollback() {
  echo "Install failed; putting every file back." >&2
  for f in "$bashrc" "$envd" "$hook" "$tmux_conf"; do
    b="$backup/$(echo "$f" | tr / _)"
    if [[ -f $b ]]; then cp -a "$b" "$f"; else rm -f "$f"; fi
  done
  rm -rf "$dir"
  [[ -d $backup/dir ]] && cp -a "$backup/dir" "$dir"
  echo "Backup kept in $backup" >&2
}
trap rollback ERR

# Replace (or add) the marked block in a file.
put_block() {
  local file=$1 body=$2 tmp
  mkdir -p "$(dirname "$file")"
  [[ -f $file ]] && cp -a "$file" "$file.bak.$stamp"
  tmp=$(mktemp)
  [[ -f $file ]] && awk -v b="$begin" -v e="$end" '$0==b{skip=1} !skip{print} $0==e{skip=0}' "$file" >"$tmp"
  printf '%s\n%s\n%s\n' "$begin" "$body" "$end" >>"$tmp"
  cat "$tmp" >"$file"
  rm -f "$tmp"
}

# ---- Files --------------------------------------------------------------------------
mkdir -p "$dir/light" "$dir/night" "$dir/none"
items=()
[[ -f $dir/items ]] && mapfile -t items <"$dir/items"
for i in "${want[@]}"; do [[ " ${items[*]} " == *" $i "* ]] || items+=("$i"); done
printf '%s\n' "${items[@]}" >"$dir/items"
for v in light night; do install -m 644 "$here/$v/fzf.colors" "$here/$v/lazygit.yml" "$here/$v/tmux.conf" "$dir/$v/"; done
: >"$dir/none/fzf.colors"; : >"$dir/none/tmux.conf"; echo "{}" >"$dir/none/lazygit.yml"
install -m 644 "$here/env.sh" "$dir/env.sh"
install -m 755 "$here/theme-hook" "$dir/theme-hook"
install -m 755 "$here/uninstall.sh" "$dir/uninstall.sh"
mkdir -p "$(dirname "$hook")"
install -m 755 "$here/theme-hook" "$hook"

# Shells: one marked line in ~/.bashrc, after Omarchy's own defaults.
put_block "$bashrc" "[[ -r \"$dir/env.sh\" ]] && source \"$dir/env.sh\""

# Desktop: fzf and lazygit started from the menu never see ~/.bashrc.
envd_body=""
installed fzf && envd_body+="export FZF_DEFAULT_OPTS_FILE=\"$dir/current/fzf.colors\""$'\n'
installed lazygit && envd_body+="export LG_CONFIG_FILE=\"$config_home/lazygit/config.yml,$dir/current/lazygit.yml\""$'\n'
if [[ -n $envd_body ]]; then
  mkdir -p "$(dirname "$envd")"
  printf '# Colored Pencils extras (remove this file to undo; applies at next login)\n%s' "$envd_body" >"$envd"
fi
if installed lazygit; then
  mkdir -p "$config_home/lazygit"
  [[ -f $config_home/lazygit/config.yml ]] || : >"$config_home/lazygit/config.yml"
fi

if installed tmux; then
  [[ -f $tmux_conf ]] || { [[ -f $HOME/.tmux.conf ]] && tmux_conf="$HOME/.tmux.conf"; }
  put_block "$tmux_conf" "source-file -q \"$dir/current/tmux.conf\""
fi

if installed bat; then
  bat_dir="$(bat --config-dir)/themes"
  mkdir -p "$bat_dir"
  install -m 644 "$here/light/bat.tmTheme" "$bat_dir/Colored Pencils.tmTheme"
  install -m 644 "$here/night/bat.tmTheme" "$bat_dir/Colored Pencils Night.tmTheme"
  bat cache --build >/dev/null
fi

# Point "current" at the right colors for the theme in use now.
bash "$dir/theme-hook"

trap - ERR
rm -rf "$backup"
echo "Installed extras: ${items[*]} (now using: $(readlink "$dir/current") colors)."
echo "New terminals pick them up now; programs started from the menu after the next login."
