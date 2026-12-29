#!/usr/bin/env bash
# Build IEEE TCAD journal manuscript (delegates to ieee-manuscript-layout/scripts/build_paper.sh).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAYOUT_BUILD="$(cd "${SCRIPT_DIR}/../../ieee-manuscript-layout/scripts" && pwd)/build_paper.sh"

exec "${LAYOUT_BUILD}" "$@"
