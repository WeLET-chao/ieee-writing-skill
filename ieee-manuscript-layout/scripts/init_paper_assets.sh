#!/usr/bin/env bash
# Initialize manuscript directory layout and copy IEEE LaTeX templates when missing.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SCOPING_TEMPLATES="$(cd "${SKILL_DIR}/../ieee-manuscript-scoping/templates" && pwd)"
BIB_TEMPLATES="$(cd "${SKILL_DIR}/../ieee-manuscript-bib/templates" && pwd)"
FIG_TEMPLATES="$(cd "${SKILL_DIR}/../ieee-manuscript-figures/templates" && pwd)"
LIT_SCRIPTS="$(cd "${SKILL_DIR}/../ieee-literature-pipeline/scripts" && pwd)"
TEMPLATE_DIR="${SKILL_DIR}/templates"

PAPER_DIR="${PAPER_DIR:-${PWD}/paper}"
BOOTSTRAP_TEX=0
MODE="conference"

usage() {
  cat <<'EOF'
Usage: init_paper_assets.sh [--bootstrap-tex] [--journal] [--dir <path>]

  Default: create manuscript subdirs + install IEEEtran.cls, IEEEabrv.bib, .latexmkrc
            when missing under PAPER_DIR (default: ./paper).

  --bootstrap-tex: also install main.tex, references.bib, writing_plan.md, and
                   generate_figures.py when missing.
  --journal:       use main_journal.tex instead of conference main.tex with --bootstrap-tex.
  --dir <path>:    override target PAPER_DIR (e.g., --dir . for root-level manuscript repos).
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --bootstrap-tex) BOOTSTRAP_TEX=1; shift ;;
    --journal) MODE="journal"; shift ;;
    --dir) PAPER_DIR="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

mkdir -p \
  "${PAPER_DIR}/figures" \
  "${PAPER_DIR}/references" \
  "${PAPER_DIR}/scripts" \
  "${PAPER_DIR}/out/pdf_pages"

copy_if_missing() {
  local src="$1"
  local dst="$2"
  if [[ -f "${dst}" ]]; then
    echo "keep existing: ${dst}"
  else
    cp "${src}" "${dst}"
    echo "installed: ${dst}"
  fi
}

copy_if_missing "${TEMPLATE_DIR}/IEEEtran.cls" "${PAPER_DIR}/IEEEtran.cls"
copy_if_missing "${TEMPLATE_DIR}/IEEEabrv.bib" "${PAPER_DIR}/IEEEabrv.bib"
copy_if_missing "${TEMPLATE_DIR}/.latexmkrc" "${PAPER_DIR}/.latexmkrc"
copy_if_missing "${TEMPLATE_DIR}/.gitignore" "${PAPER_DIR}/.gitignore"
if [[ -f "${LIT_SCRIPTS}/sync_papers_corpus.sh" ]]; then
  copy_if_missing "${LIT_SCRIPTS}/sync_papers_corpus.sh" "${PAPER_DIR}/scripts/sync_papers_corpus.sh"
  chmod +x "${PAPER_DIR}/scripts/sync_papers_corpus.sh"
fi

if [[ "${BOOTSTRAP_TEX}" -eq 1 ]]; then
  if [[ "${MODE}" == "journal" && -f "${TEMPLATE_DIR}/main_journal.tex" ]]; then
    copy_if_missing "${TEMPLATE_DIR}/main_journal.tex" "${PAPER_DIR}/main.tex"
  else
    copy_if_missing "${TEMPLATE_DIR}/main.tex" "${PAPER_DIR}/main.tex"
  fi
  if [[ ! -f "${PAPER_DIR}/reference.bib" ]]; then
    copy_if_missing "${BIB_TEMPLATES}/reference.bib" "${PAPER_DIR}/references.bib"
  fi
  if [[ -f "${SCOPING_TEMPLATES}/writing_plan.md" ]]; then
    copy_if_missing "${SCOPING_TEMPLATES}/writing_plan.md" "${PAPER_DIR}/writing_plan.md"
  fi
  if [[ -f "${FIG_TEMPLATES}/generate_figures.template.py" ]]; then
    copy_if_missing "${FIG_TEMPLATES}/generate_figures.template.py" "${PAPER_DIR}/scripts/generate_figures.py"
  fi
fi

echo "Paper layout ready under ${PAPER_DIR} (mode=${MODE})"
