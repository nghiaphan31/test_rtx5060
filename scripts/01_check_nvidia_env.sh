#!/usr/bin/env bash
# 01_check_nvidia_env.sh — Vérification drivers NVIDIA, nvidia-smi et paramètres de base GPU.
# Écrit les résultats dans reports/logs/

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_LOGS="$REPO_ROOT/reports/logs"
mkdir -p "$REPORTS_LOGS"

STAMP="$(date +%Y%m%d_%H%M%S)"
LOG="$REPORTS_LOGS/01_nvidia_env_${STAMP}.log"
REPORT="$REPORTS_LOGS/01_nvidia_env_${STAMP}.txt"

exec > >(tee -a "$LOG") 2>&1

echo "=== Vérification environnement NVIDIA — $(date -Iseconds) ==="

# 1.1 Drivers et CUDA
echo ""
echo "--- nvidia-smi ---"
if ! command -v nvidia-smi &>/dev/null; then
  echo "ERREUR: nvidia-smi introuvable. Installez le driver NVIDIA."
  exit 1
fi
nvidia-smi

echo ""
echo "--- Versions (driver, CUDA) ---"
nvidia-smi --query-gpu=driver_version,name,memory.total --format=csv,noheader
echo "Kernel: $(uname -r)"

# 1.2 Paramètres de base GPU
echo ""
echo "--- Puissance, température, performance ---"
nvidia-smi --query-gpu=power.limit,power.max_limit,temperature.gpu,power.management_limit_constraint --format=csv 2>/dev/null || true
nvidia-smi -q -d PERFORMANCE,POWER,TEMPERATURE 2>/dev/null | head -80

# Persistence mode (optionnel)
echo ""
echo "--- Persistence mode ---"
if nvidia-smi -pm 1 2>/dev/null; then
  echo "Persistence mode activé (utile pour tests longs)."
else
  echo "Persistence mode non activé (éventuellement besoin de droits root)."
fi

# Résumé pour rapport
{
  echo "Rapport 01 — Environnement NVIDIA"
  echo "Date: $(date -Iseconds)"
  echo "Hostname: $(hostname)"
  echo "Kernel: $(uname -r)"
  nvidia-smi -L
  nvidia-smi --query-gpu=name,driver_version,memory.total,power.limit,temperature.gpu --format=csv
} > "$REPORT"

echo ""
echo "Log: $LOG"
echo "Rapport: $REPORT"
