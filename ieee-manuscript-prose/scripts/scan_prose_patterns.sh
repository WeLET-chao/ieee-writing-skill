#!/usr/bin/env bash
# Quick grep pass for common IEEE prose issues (ieee-manuscript-prose/reference.md §4.1–§4.3).
set -euo pipefail

if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
elif [ -n "${TEX_GLOB:-}" ]; then
  # shellcheck disable=SC2206
  TARGETS=(${TEX_GLOB})
elif [ -f "main.tex" ]; then
  TARGETS=("main.tex")
elif compgen -G "paper/*.tex" >/dev/null; then
  TARGETS=(paper/*.tex)
else
  echo "Usage: $0 <file-or-dir> [...]" >&2
  echo "Or set TEX_GLOB, or run in a directory containing main.tex or paper/*.tex." >&2
  exit 1
fi

RG_TEX=(rg -n -P --glob '*.tex')
# Match non-comment LaTeX prefix: \\. consumes \%, \;, \\, etc., while an unescaped % stops the match.
NON_COMMENT='^(?:[^%\n\\]|\\.)*?'

echo "=== Semicolons in non-comment body (excludes LaTeX \\; math spacing; manual review) ==="
"${RG_TEX[@]}" "${NON_COMMENT};" "${TARGETS[@]}" || true

echo
echo "=== Em dashes --- in non-comment TeX (must report / remove) ==="
"${RG_TEX[@]}" "${NON_COMMENT}---" "${TARGETS[@]}" || true

echo
echo "=== Informal figure verbs / conversational connectors ==="
"${RG_TEX[@]}" "${NON_COMMENT}(\b(plots|plotted|hides|forms a loop)\b|\bThus,)" "${TARGETS[@]}" || true

echo
echo "=== Stray Markdown spans (\`...\` or **bold**) in non-comment TeX ==="
"${RG_TEX[@]}" "${NON_COMMENT}((?<!\`)(\`[^\`\n]+\`)(?!\`)|\*\*[^*\n]+\*\*)" "${TARGETS[@]}" || true

echo
echo "=== Stiff openers / weak phrasing (sample) ==="
"${RG_TEX[@]}" "${NON_COMMENT}(\bFor (the evaluation|comparison)\b|\breports\b.*\bonly\b|\bemploys Table\b)" "${TARGETS[@]}" || true

echo
echo "=== Italic math micro units (prefer upright \\textmu m) ==="
"${RG_TEX[@]}" "${NON_COMMENT}(\\\\mu\\\\,\\\\mathrm\{m\}|\\\\mu\\\\mathrm\{m\}|\\\$\\\\mu\\\$m)" "${TARGETS[@]}" || true

echo
echo "Done. Rewrite hits using ieee-manuscript-prose/reference.md §4.1–§4.3."
