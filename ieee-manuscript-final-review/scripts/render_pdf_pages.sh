#!/usr/bin/env bash
# Rasterize compiled IEEE PDF pages for visual review (reference.md §1).
# Auto-detects PAPER_DIR (cwd or ./paper) and MAIN_TEX (main.tex / 0_main_*.tex).
set -euo pipefail

detect_paper_dir() {
  if [[ -n "${PAPER_DIR:-}" ]]; then
    echo "${PAPER_DIR}"
    return
  fi
  if [[ -f "${PWD}/main.tex" || -f "${PWD}/0_main_ieee_trans.tex" || -f "${PWD}/0_main_ieee_conference.tex" ]]; then
    echo "${PWD}"
    return
  fi
  if [[ -d "${PWD}/paper" ]]; then
    echo "${PWD}/paper"
    return
  fi
  local root
  root="$(git rev-parse --show-toplevel 2>/dev/null || echo "${PWD}")"
  if [[ -d "${root}/paper" ]]; then
    echo "${root}/paper"
  else
    echo "${root}"
  fi
}

detect_main_tex() {
  local dir="$1"
  if [[ -n "${MAIN_TEX:-}" ]]; then
    echo "${MAIN_TEX}"
    return
  fi
  for cand in main.tex 0_main_ieee_trans.tex 0_main_ieee_conference.tex; do
    if [[ -f "${dir}/${cand}" ]]; then
      echo "${cand}"
      return
    fi
  done
  echo "main.tex"
}

PAPER_DIR="$(detect_paper_dir)"
MAIN_TEX="$(detect_main_tex "${PAPER_DIR}")"
PDF_NAME="${MAIN_TEX%.tex}.pdf"
PDF_PATH="${PAPER_DIR}/${PDF_NAME}"
OUT_DIR="${OUT_DIR:-${PAPER_DIR}/out/pdf_pages}"
DPI="${DPI:-180}"

if [[ ! -f "${PDF_PATH}" ]]; then
  echo "Missing PDF: ${PDF_PATH}" >&2
  echo "Run ieee-manuscript-layout/scripts/build_paper.sh first." >&2
  exit 1
fi

mkdir -p "${OUT_DIR}"
pdftoppm -png -r "${DPI}" "${PDF_PATH}" "${OUT_DIR}/page"

echo "Rendered pages under ${OUT_DIR}/page-*.png"
