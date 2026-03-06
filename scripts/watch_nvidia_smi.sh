#!/usr/bin/env bash
# watch_nvidia_smi.sh — Enregistre nvidia-smi périodiquement dans un fichier.
# Usage: ./watch_nvidia_smi.sh [interval_seconds] [output_file]
# Exemple: ./watch_nvidia_smi.sh 2 reports/logs/nvidia_smi_stress.log

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_LOGS="$REPO_ROOT/reports/logs"
mkdir -p "$REPORTS_LOGS"

INTERVAL="${1:-5}"
STAMP="$(date +%Y%m%d_%H%M%S)"
OUT="${2:-$REPORTS_LOGS/nvidia_smi_watch_${STAMP}.log}"

echo "nvidia-smi toutes les ${INTERVAL} s -> $OUT (Ctrl+C pour arrêter)"
while true; do
  echo "--- $(date -Iseconds) ---" >> "$OUT"
  nvidia-smi --query-gpu=timestamp,name,temperature.gpu,utilization.gpu,utilization.memory,memory.used,memory.total,clocks.current.graphics,clocks.current.memory,power.draw --format=csv,noheader >> "$OUT" 2>&1 || true
  sleep "$INTERVAL"
done
