#!/usr/bin/env python3
"""List BibTeX keys cited in IEEE LaTeX source files (follows \\input includes)."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

CITE_PATTERN = re.compile(r"\\cite[a-zA-Z*]*\{([^}]+)\}")
INPUT_PATTERN = re.compile(r"\\(?:input|include)\{([^}]+)\}")


def _strip_comments(text: str) -> str:
    return "\n".join(re.sub(r"(?<!\\)%.*", "", line) for line in text.splitlines())


def _expand_tex_files(roots: list[Path]) -> list[Path]:
    seen: list[Path] = []
    visited: set[Path] = set()

    def walk(path: Path) -> None:
        resolved = path.resolve()
        if resolved in visited or not resolved.is_file():
            return
        visited.add(resolved)
        seen.append(resolved)
        cleaned = _strip_comments(resolved.read_text(encoding="utf-8"))
        for match in INPUT_PATTERN.finditer(cleaned):
            ref = match.group(1).strip()
            cand = resolved.parent / (ref if ref.endswith(".tex") else f"{ref}.tex")
            if cand.is_file():
                walk(cand)

    for root in roots:
        walk(root)
    return seen


def extract_cited_keys(tex_paths: list[Path]) -> list[str]:
    """Return sorted unique citation keys from the given TeX files and \\input children."""
    keys: set[str] = set()
    for path in _expand_tex_files(tex_paths):
        text = _strip_comments(path.read_text(encoding="utf-8"))
        for match in CITE_PATTERN.finditer(text):
            for key in match.group(1).split(","):
                cleaned = key.strip()
                if cleaned:
                    keys.add(cleaned)
    return sorted(keys)


def _auto_detect_tex(cwd: Path) -> list[Path]:
    candidates = [
        cwd / "main.tex",
        cwd / "0_main_ieee_trans.tex",
        cwd / "0_main_ieee_conference.tex",
        cwd / "paper" / "main.tex",
        cwd / "paper" / "0_main_ieee_trans.tex",
        cwd / "paper" / "0_main_ieee_conference.tex",
    ]
    for cand in candidates:
        if cand.is_file():
            return [cand]
    raise FileNotFoundError(
        "No main TeX file found in cwd or ./paper; pass TeX file paths explicitly."
    )


def _auto_detect_bib(base_dir: Path) -> Path | None:
    for name in ("references.bib", "reference.bib"):
        cand = base_dir / name
        if cand.is_file():
            return cand
    return None


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "tex_files",
        nargs="*",
        type=Path,
        help="TeX files to scan (default: auto-detect main.tex or 0_main_*.tex in cwd or ./paper)",
    )
    parser.add_argument(
        "--bib",
        type=Path,
        default=None,
        help="Optional .bib file (auto-detects references.bib / reference.bib next to main TeX if omitted)",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    tex_files = args.tex_files or _auto_detect_tex(Path.cwd())
    tex_files = [p.resolve() for p in tex_files]

    cited = extract_cited_keys(tex_files)
    print(f"Cited keys ({len(cited)}):")
    for key in cited:
        print(f"  {key}")

    bib_path = args.bib.resolve() if args.bib is not None else _auto_detect_bib(tex_files[0].parent)
    if bib_path is not None:
        bib_text = bib_path.read_text(encoding="utf-8")
        bib_keys = set(re.findall(r"@\w+\{([^,\s]+)\s*,", bib_text))
        missing = [k for k in cited if k not in bib_keys]
        if missing:
            print(f"\nMissing from {bib_path}:")
            for key in missing:
                print(f"  {key}")
            return 1
        print(f"\nAll {len(cited)} cited keys found in {bib_path}")

    return 0


if __name__ == "__main__":
    sys.exit(main())
