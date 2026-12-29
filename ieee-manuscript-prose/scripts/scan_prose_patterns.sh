#!/usr/bin/env bash
# Quick audit pass for common IEEE prose, caption, and parenthetical issues
# (ieee-manuscript-prose/reference.md §3–§4 and ieee-manuscript-figures/reference.md §3).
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
echo "=== Internal pipeline / collection artifacts (manual review) ==="
"${RG_TEX[@]}" -i "${NON_COMMENT}\b(source-pdf|uncached|unparsed|pdf-gated|raw payload|scraper|crawler)\b" "${TARGETS[@]}" || true

echo
echo "=== Redundant trivial-fraction %, long parentheticals (>=15w), density & overlong captions (>35w) ==="
python3 - "${TARGETS[@]}" <<'PY'
import re, sys
from pathlib import Path

def strip_comments(text: str) -> str:
    return "\n".join(re.sub(r"(?<!\\)%.*", "", line) for line in text.splitlines())

def extract_braced(text: str, start: int) -> tuple[str, int]:
    depth, i = 0, start
    while i < len(text):
        ch = text[i]
        if ch == "\\" and i + 1 < len(text):
            i += 2
            continue
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return text[start + 1 : i], i + 1
        i += 1
    return text[start + 1 :], len(text)

TRIVIAL_PCT_RE = re.compile(
    r"(?<!\d)(?:\$?[1-9]/10\$?\s*\(\s*\$?[1-9]0(?:\.0)?\\?%\$?\s*\)"
    r"|\$?([1-5])/\1\$?\s*\(\s*\$?100(?:\.0)?\\?%\$?\s*\))"
)

paths = []
for arg in sys.argv[1:]:
    p = Path(arg)
    if p.is_dir():
        paths.extend(sorted(p.rglob("*.tex")))
    elif p.is_file():
        paths.append(p)

for p in paths:
    raw = p.read_text(encoding="utf-8", errors="ignore")
    clean = strip_comments(raw)

    # 1. Overlong figure/table captions (>35 words)
    for m in re.finditer(r"\\caption\{", clean):
        content, _ = extract_braced(clean, m.end() - 1)
        words = len(re.sub(r"\\[a-zA-Z]+\*?", " ", content).split())
        if words > 35:
            ln = clean[: m.start()].count("\n") + 1
            snippet = " ".join(content.split())[:95]
            print(f"  [CAPTION >35w] {p}:{ln} ({words}w): {snippet}...")

    # 2. Prose parenthetical density, long parentheticals (>=15w), and trivial-fraction %
    body = clean.split("\\begin{abstract}", 1)[-1]
    prose = re.sub(
        r"\\begin\{(table\*?|equation|align\*?|algorithm|figure\*?)\}.*?\\end\{\1\}",
        "",
        body,
        flags=re.S,
    )
    prose_words = len(re.sub(r"\\[a-zA-Z]+\*?", " ", prose).split())
    parens = []
    for m in re.finditer(r"(?<!\\)\(([^()\n]{4,})\)", prose):
        inside = m.group(1).strip()
        if inside.startswith("\\ref") or inside.startswith("\\eqref"):
            continue
        parens.append(inside)
    if parens and prose_words > 0:
        ratio = prose_words / len(parens)
        if ratio < 35.0:
            print(
                f"  [PAREN DENSITY] {p}: {len(parens)} parentheticals in ~{prose_words} prose words "
                f"(1 every {ratio:.1f} words; target >45-50)"
            )
    in_env = 0
    for idx, line in enumerate(clean.splitlines(), 1):
        if re.search(r"\\begin\{(table\*?|equation|align\*?|algorithm|figure\*?)\}", line):
            in_env += 1
        if in_env == 0:
            for m in TRIVIAL_PCT_RE.finditer(line):
                print(f"  [TRIVIAL PCT] {p}:{idx}: {m.group(0)}")
            for m in re.finditer(r"(?<!\\)\(([^()\n]{20,})\)", line):
                inside = m.group(1).strip()
                wc = len(re.sub(r"\\[a-zA-Z]+\*?", " ", inside).split())
                if wc >= 15:
                    print(f"  [LONG PAREN {wc}w] {p}:{idx}: ({inside[:90]}...)")
        if re.search(r"\\end\{(table\*?|equation|align\*?|algorithm|figure\*?)\}", line):
            in_env = max(0, in_env - 1)
PY

echo
echo "Done. Rewrite hits using ieee-manuscript-prose/reference.md §3–§4 and ieee-manuscript-figures/reference.md §3."
