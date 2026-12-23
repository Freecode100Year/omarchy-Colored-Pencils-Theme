#!/bin/bash
# Compile the shutdown animation's shader after editing it.
# Needs qsb (sudo pacman -S qt6-shadertools), or QSB=/path/to/qsb.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../shutdown/plugin"
"${QSB:-/usr/lib/qt6/bin/qsb}" --glsl "300 es,330" -o vortex.frag.qsb vortex.frag
echo "shutdown/plugin/vortex.frag.qsb"
