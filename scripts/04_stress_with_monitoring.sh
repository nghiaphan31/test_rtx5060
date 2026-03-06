#!/usr/bin/env bash
# 04_stress_with_monitoring.sh — Stress GPU prolongé (gpu-burn) avec enregistrement thermique.
# Usage: ./04_stress_with_monitoring.sh [duration_seconds]
# Exemple: ./04_stress_with_monitoring.sh 7200   # 2 h

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_LOGS="$REPO_ROOT/reports/logs"
mkdir -p "$REPORTS_LOGS"

DURATION="${1:-3600}"
STAMP="$(date +%Y%m%d_%H%M%S)"
LOG="$REPORTS_LOGS/04_stress_${DURATION}s_${STAMP}.log"
SMI_LOG="$REPORTS_LOGS/04_nvidia_smi_stress_${STAMP}.log"

if ! command -v gpu-burn &>/dev/null; then
  echo "gpu-burn introuvable. Installez-le d'abord."
  exit 1
fi

echo "Stress ${DURATION} s avec monitoring. Log: $LOG — nvidia-smi: $SMI_LOG"

# Démarrer le monitoring en arrière-plan (toutes les 3 s)
(
  while true; do
    echo "--- $(date -Iseconds) ---" >> "$SMI_LOG"
    nvidia-smi --query-gpu=timestamp,temperature.gpu,utilization.gpu,memory.used,clocks.current.graphics,power.draw --format=csv,noheader >> "$SMI_LOG" 2>&1 || true
    sleep 3
  done
) &
MONITOR_PID=$!
trap "kill $MONITOR_PID 2>/dev/null || true" EXIT

exec > >(tee -a "$LOG") 2>&1

gpu-burn -d "$DURATION" -m 90% || true

kill $MONITOR_PID 2>/dev/null || true
echo "Fin stress — $(date -Iseconds)"
