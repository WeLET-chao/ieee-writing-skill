#!/usr/bin/env bash
# Build an IEEE manuscript PDF with latexmk and print page count.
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

if [[ ! -f "${PAPER_DIR}/${MAIN_TEX}" ]]; then
  echo "Missing ${PAPER_DIR}/${MAIN_TEX} (override with PAPER_DIR=... MAIN_TEX=...)" >&2
  exit 1
fi

cd "${PAPER_DIR}"
latexmk -pdf "${MAIN_TEX}"

if command -v pdfinfo >/dev/null 2>&1; then
  pdfinfo "${PDF_NAME}" | grep -E '^Pages:' || true
fi

echo "Built: ${PAPER_DIR}/${PDF_NAME}"
