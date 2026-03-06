#!/usr/bin/env bash
# 03_run_cuda_memtest.sh — Test intégrité VRAM avec cuda_memtest.
# Nécessite d'avoir compilé cuda_memtest (voir README).
# Usage: ./03_run_cuda_memtest.sh [passes]
# Exemple: ./03_run_cuda_memtest.sh 5

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_LOGS="$REPO_ROOT/reports/logs"
mkdir -p "$REPORTS_LOGS"

PASSES="${1:-3}"
STAMP="$(date +%Y%m%d_%H%M%S)"
LOG="$REPORTS_LOGS/03_cuda_memtest_${PASSES}passes_${STAMP}.log"

# Chercher l'exécutable (build local, PATH, ou CUDA samples)
CUDA_MEMTEST_BIN=""
if [[ -x "$REPO_ROOT/cuda_memtest/build/cuda_memtest" ]]; then
  CUDA_MEMTEST_BIN="$REPO_ROOT/cuda_memtest/build/cuda_memtest"
elif command -v cuda_memtest &>/dev/null; then
  CUDA_MEMTEST_BIN="cuda_memtest"
elif [[ -x /usr/local/cuda/extras/demo_suite/cuda_memtest ]]; then
  CUDA_MEMTEST_BIN="/usr/local/cuda/extras/demo_suite/cuda_memtest"
fi

if [[ -z "$CUDA_MEMTEST_BIN" ]]; then
  echo "cuda_memtest introuvable. Compilez avec: ./scripts/build_cuda_memtest.sh"
  echo "Ou: cd cuda_memtest && mkdir build && cd build && cmake -DCMAKE_CUDA_ARCHITECTURES=90 .. && make"
  exit 1
fi

echo "Lancement cuda_memtest: ${PASSES} passes. Log: $LOG"
exec > >(tee -a "$LOG") 2>&1

"$CUDA_MEMTEST_BIN" --num_passes "$PASSES" || true

echo "Fin cuda_memtest — $(date -Iseconds)"
