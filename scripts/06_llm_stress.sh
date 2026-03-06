#!/usr/bin/env bash
# 06_llm_stress.sh — Simulation charge LLM prolongée (Ollama) avec monitoring.
# Usage: ./06_llm_stress.sh [duration_minutes] [model]
# Exemple: ./06_llm_stress.sh 60 llama3.2:8b

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_LOGS="$REPO_ROOT/reports/logs"
mkdir -p "$REPORTS_LOGS"

DURATION_MIN="${1:-60}"
MODEL="${2:-llama3.2:8b}"
STAMP="$(date +%Y%m%d_%H%M%S)"
LOG="$REPORTS_LOGS/06_llm_stress_${STAMP}.log"
SMI_LOG="$REPORTS_LOGS/06_nvidia_smi_llm_${STAMP}.log"

if ! command -v ollama &>/dev/null; then
  echo "Ollama introuvable. Installez depuis https://ollama.com"
  exit 1
fi

echo "Charge LLM: modèle=$MODEL, durée=${DURATION_MIN} min. Log: $LOG"

# Démarrer monitoring nvidia-smi en arrière-plan
(
  while true; do
    echo "--- $(date -Iseconds) ---" >> "$SMI_LOG"
    nvidia-smi --query-gpu=timestamp,temperature.gpu,utilization.gpu,memory.used,memory.total,power.draw --format=csv,noheader >> "$SMI_LOG" 2>&1 || true
    sleep 5
  done
) &
MONITOR_PID=$!
trap "kill $MONITOR_PID 2>/dev/null || true" EXIT

exec > >(tee -a "$LOG") 2>&1

END=$((SECONDS + DURATION_MIN * 60))
PROMPTS=("Rédige une courte liste de 3 idées." "Explique en une phrase ce qu'est un LLM." "Donne un exemple de boucle en Python." "Résume en 2 phrases l'importance du test matériel.")

echo "Début boucle de prompts — $(date -Iseconds)"
i=0
while ((SECONDS < END)); do
  p="${PROMPTS[$((i % ${#PROMPTS[@]}))]}"
  echo "--- Prompt $((i+1)): $p ---"
  ollama run "$MODEL" "$p" --verbose 2>&1 || true
  ((i++)) || true
  sleep 2
done

kill $MONITOR_PID 2>/dev/null || true
echo "Fin charge LLM — $(date -Iseconds). Total prompts: $i"
