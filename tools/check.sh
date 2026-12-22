#!/bin/bash
# Run every check: tools/check.py (TOML, contrast, wallpapers, READMEs,
# generated extras), bash syntax, shellcheck when it is installed, and the
# screensaver's QML when Quickshell is (it loads it in preview mode headless
# only on a desktop session, so here it is a syntax check through qmllint).
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
fail=0

python3 tools/check.py || fail=1

mapfile -t scripts < <(git ls-files '*.sh' 'screensaver/colored-pencils-screensaver' 'sounds/colored-pencils-sounds' 'extras/theme-hook' 2>/dev/null || find . -name '*.sh' -not -path './.git/*')
for s in "${scripts[@]}"; do
  bash -n "$s" || { echo "bash syntax error: $s"; fail=1; }
done
if command -v shellcheck >/dev/null; then
  shellcheck -S warning "${scripts[@]}" || fail=1
else
  echo "shellcheck not installed; skipped (it runs on GitHub)"
fi

qmllint=$(command -v qmllint6 || command -v qmllint || ls /usr/lib/qt6/bin/qmllint 2>/dev/null || true)
if [[ -n $qmllint ]]; then
  # Quickshell's own types are unknown to qmllint; only real syntax errors fail.
  out=$("$qmllint" screensaver/shell.qml 2>&1) || true
  if grep -qiE "syntax error|Expected token|Unexpected token" <<<"$out"; then echo "$out"; fail=1; fi
fi

((fail)) && { echo "checks failed"; exit 1; }
echo "all checks passed"
