# shellcheck shell=bash
# Sourced from ~/.bashrc by the Colored Pencils extras. The desktop-wide
# variables (fzf, lazygit) come from ~/.config/uwsm/env.d/60-colored-pencils-extras;
# they are repeated here so terminals opened before the next login get them too.
# bat's theme can only come from here: Omarchy's bash defaults set BAT_THEME=ansi.
__cp="$HOME/.local/share/colored-pencils-extras"
if [[ -d $__cp ]]; then
  grep -qx fzf "$__cp/items" 2>/dev/null && export FZF_DEFAULT_OPTS_FILE="$__cp/current/fzf.colors"
  grep -qx lazygit "$__cp/items" 2>/dev/null && export LG_CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/lazygit/config.yml,$__cp/current/lazygit.yml"
  if grep -qx bat "$__cp/items" 2>/dev/null; then
    case $(readlink "$__cp/current") in
      light) export BAT_THEME="Colored Pencils" ;;
      night) export BAT_THEME="Colored Pencils Night" ;;
    esac
  fi
fi
unset __cp
