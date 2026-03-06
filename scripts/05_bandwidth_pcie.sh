#!/usr/bin/env bash
# 05_bandwidth_pcie.sh — Bande passante VRAM (CUDA bandwidthTest) et config PCIe (nvidia-smi -q).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_LOGS="$REPO_ROOT/reports/logs"
mkdir -p "$REPORTS_LOGS"

STAMP="$(date +%Y%m%d_%H%M%S)"
LOG="$REPORTS_LOGS/05_bandwidth_pcie_${STAMP}.log"
REPORT="$REPORTS_LOGS/05_bandwidth_pcie_${STAMP}.txt"

exec > >(tee -a "$LOG") 2>&1

echo "=== Bande passante et PCIe — $(date -Iseconds) ==="

# 4.2 PCIe et infos GPU (nvidia-smi -q ; -d PCIE peut être non supporté sur certains drivers)
echo ""
echo "--- Configuration GPU et PCIe (nvidia-smi -q) ---"
nvidia-smi -q | tee -a "$REPORT" || true

# 4.1 Bande passante (bandwidthTest ou nvbandwidth)
echo ""
echo "--- Bande passante ---"
if command -v bandwidthTest &>/dev/null; then
  bandwidthTest 2>&1 | tee -a "$REPORT"
elif [[ -x /usr/local/cuda/extras/demo_suite/bandwidthTest ]]; then
  /usr/local/cuda/extras/demo_suite/bandwidthTest 2>&1 | tee -a "$REPORT"
elif [[ -x "$REPO_ROOT/nvbandwidth/nvbandwidth" ]]; then
  echo "Utilisation de nvbandwidth (NVIDIA, remplaçant de bandwidthTest)."
  "$REPO_ROOT/nvbandwidth/nvbandwidth" 2>&1 | tee -a "$REPORT"
else
  echo "bandwidthTest / nvbandwidth introuvables. Pour nvbandwidth: cd nvbandwidth && cmake . && make"
  echo "Voir: https://github.com/NVIDIA/nvbandwidth"
fi

echo ""
echo "Log: $LOG — Rapport: $REPORT"
