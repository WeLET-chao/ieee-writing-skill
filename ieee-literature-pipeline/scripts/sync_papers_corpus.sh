#!/usr/bin/env bash
# Synchronize local gitignored papers/<slug>/ full-text reference corpus with the
# isolated 'bib-corpus' branch so 'main' stays Overleaf-compatible (<7 MB editable text).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if ! git -C "$REPO_ROOT" rev-parse --show-toplevel >/dev/null 2>&1; then
  echo "ERROR: $REPO_ROOT is not inside a Git repository." >&2
  exit 1
fi
REPO_ROOT="$(git -C "$REPO_ROOT" rev-parse --show-toplevel)"
cd "$REPO_ROOT"

BRANCH="${BIB_CORPUS_BRANCH:-bib-corpus}"
REMOTE="${BIB_CORPUS_REMOTE:-origin}"

mode="${1:-status}"
shift || true

case "$mode" in
  unpack)
    if git ls-remote --exit-code --heads "$REMOTE" "$BRANCH" >/dev/null 2>&1; then
      git fetch "$REMOTE" "$BRANCH:$BRANCH" 2>/dev/null || git fetch "$REMOTE" "$BRANCH"
      REF="FETCH_HEAD"
    elif git show-ref --verify --quiet "refs/heads/$BRANCH"; then
      REF="$BRANCH"
    else
      echo "ERROR: Branch '$BRANCH' not found locally or on '$REMOTE'." >&2
      exit 1
    fi
    git archive "$REF" papers | tar -x
    count=$(find papers -mindepth 2 -maxdepth 2 -name 'paper.md' 2>/dev/null | wc -l)
    echo "[OK] Unpacked $count paper directories from $BRANCH into local papers/ (gitignored on main)."
    ;;
  pack)
    do_push=0
    if [[ "${1:-}" == "--push" ]]; then
      do_push=1
    fi
    mapfile -t files < <(find papers -mindepth 1 -maxdepth 4 -type f \
      \( -name 'paper.md' -o -name 'analysis.md' -o -name 'provenance.json' \
         -o -name 'siftra_metadata.json' -o -name 'references_enriched.json' \
         -o -name 'audit_manifest.json' -o -name 'extraction_confidence.json' \
         -o -name 'PENDING_SIFTRA_REQUESTS.json' -o -name '*.csv' \
         -o -path 'papers/*/figures/*.json' -o -path 'papers/*/tables/*.json' \
         -o -path 'papers/*/tables/*.md' \) \
      ! -name 'README.md' 2>/dev/null | LC_ALL=C sort)
    if [[ "${#files[@]}" -eq 0 ]]; then
      echo "ERROR: No corpus files found under local papers/." >&2
      exit 1
    fi
    for extra in docs/PAPERS.md docs/SPECIAL_ARTIFACTS_PROVENANCE.md references_crosscheck_audit.md references.bib; do
      [[ -f "$extra" ]] && files+=("$extra")
    done

    tmp_idx="$(mktemp)"
    rm -f "$tmp_idx"
    trap 'rm -f "$tmp_idx"' EXIT

    if ! git show-ref --verify --quiet "refs/heads/$BRANCH"; then
      git fetch "$REMOTE" "$BRANCH:$BRANCH" >/dev/null 2>&1 || true
    fi

    readme_blob=$(printf '# Reference Full-Text Corpus (`%s` branch)\n\nFull-text `papers/<slug>/{paper.md,analysis.md,provenance.json}` corpus for L1/L2 citation verification.\nKept off `main` so Overleaf GitHub Sync stays well below the 7 MB editable-text limit.\n\nOn `main`, unpack locally with:\n```bash\nbash scripts/sync_papers_corpus.sh unpack\n```\n' "$BRANCH" | git hash-object -w --stdin)
    GIT_INDEX_FILE="$tmp_idx" git update-index --add --cacheinfo "100644,$readme_blob,README.md"
    printf '%s\0' "${files[@]}" | GIT_INDEX_FILE="$tmp_idx" xargs -0 git update-index --add --

    tree_sha=$(GIT_INDEX_FILE="$tmp_idx" git write-tree)
    parent_args=()
    if git show-ref --verify --quiet "refs/heads/$BRANCH"; then
      old_tree=$(git rev-parse "refs/heads/$BRANCH^{tree}")
      if [[ "$old_tree" == "$tree_sha" ]]; then
        echo "[OK] $BRANCH already up to date (${#files[@]} files, tree=${tree_sha:0:8})."
        if [[ "$do_push" -eq 1 ]]; then
          git push "$REMOTE" "$BRANCH"
        fi
        exit 0
      fi
      parent_args=(-p "$(git rev-parse "refs/heads/$BRANCH")")
    fi

    commit_sha=$(git commit-tree "$tree_sha" "${parent_args[@]}" -m "docs(corpus): sync ${#files[@]} full-text reference corpus files")
    git update-ref "refs/heads/$BRANCH" "$commit_sha"
    echo "[OK] Updated refs/heads/$BRANCH -> ${commit_sha:0:8} (${#files[@]} files)."
    if [[ "$do_push" -eq 1 ]]; then
      git push "$REMOTE" "$BRANCH"
    fi
    ;;
  status)
    local_cnt=$(find papers -mindepth 2 -maxdepth 2 -name 'paper.md' 2>/dev/null | wc -l || echo 0)
    text_mb=$(python3 -c '
import subprocess
from pathlib import Path
bin_ext = {".pdf",".png",".jpg",".jpeg",".gz",".zip",".zst",".eps"}
files = subprocess.check_output(["git","ls-files"]).decode().splitlines()
b = sum(Path(f).stat().st_size for f in files if Path(f).exists() and Path(f).suffix.lower() not in bin_ext)
print(f"{b/1048576:.2f}")
')
    echo "Local unpacked papers: ${local_cnt} | Tracked editable text on current branch: ${text_mb} MB / 7.00 MB Overleaf limit"
    ;;
  *)
    echo "Usage: $0 {unpack|pack [--push]|status}" >&2
    exit 1
    ;;
esac
