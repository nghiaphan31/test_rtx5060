#!/usr/bin/env bash
# 02_run_gpu_burn.sh — Test VRAM et compute avec gpu-burn.
# Usage: ./02_run_gpu_burn.sh [duration_seconds] [memory_percent]
# Exemples:
#   ./02_run_gpu_burn.sh           # défaut: 900 s (15 min), 90%
#   ./02_run_gpu_burn.sh 3600 90   # 1 h, 90% VRAM
#   ./02_run_gpu_burn.sh 14400     # 4 h, 90%

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_LOGS="$REPO_ROOT/reports/logs"
mkdir -p "$REPORTS_LOGS"

DURATION="${1:-900}"
MEMORY_PCT="${2:-90}"
STAMP="$(date +%Y%m%d_%H%M%S)"
LOG="$REPORTS_LOGS/02_gpu_burn_${DURATION}s_${STAMP}.log"

if ! command -v gpu-burn &>/dev/null; then
  echo "gpu-burn introuvable. Installez-le: sudo apt install gpu-burn (ou build depuis https://github.com/wilicc/gpu-burn)"
  exit 1
fi

echo "Lancement gpu-burn: ${DURATION} s, ${MEMORY_PCT}% VRAM. Log: $LOG"
exec > >(tee -a "$LOG") 2>&1

# Durée en secondes = argument positionnel final (pas -d, qui signifie "doubles" dans gpu-burn)
# Ordre: gpu-burn -m 95% 900
gpu-burn -m "${MEMORY_PCT}%" "$DURATION" || true

echo "Fin gpu-burn — $(date -Iseconds)"
