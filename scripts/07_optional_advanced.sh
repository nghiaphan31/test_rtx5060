#!/usr/bin/env bash
# 07_optional_advanced.sh — Tests optionnels : précision FP16/BF16 (PyTorch) et rappel pour tests multi-jours.
# Usage: ./07_optional_advanced.sh [fp16|multiday|both]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_LOGS="$REPO_ROOT/reports/logs"
mkdir -p "$REPORTS_LOGS"

MODE="${1:-both}"
STAMP="$(date +%Y%m%d_%H%M%S)"
LOG="$REPORTS_LOGS/07_optional_advanced_${STAMP}.log"

exec > >(tee -a "$LOG") 2>&1

echo "=== Tests optionnels (précision + multi-jours) — $(date -Iseconds) ==="

if [[ "$MODE" == "multiday" || "$MODE" == "both" ]]; then
  echo ""
  echo "--- Rappel tests multi-jours ---"
  echo "Pour une validation maximale, alternez manuellement sur 24–48 h :"
  echo "  - gpu-burn (2–4 h) : ./scripts/02_run_gpu_burn.sh 14400"
  echo "  - cuda_memtest (plusieurs passes)"
  echo "  - charge LLM : ./scripts/06_llm_stress.sh 120"
  echo "Surveillez l’absence de dégradation (températures, erreurs mémoire)."
fi

if [[ "$MODE" == "fp16" || "$MODE" == "both" ]]; then
  echo ""
  echo "--- Test précision FP16/BF16 (PyTorch) ---"
  if command -v python3 &>/dev/null; then
    python3 - "$REPORTS_LOGS" << 'PYEOF'
import sys
import os
logs_dir = sys.argv[1] if len(sys.argv) > 1 else "."
try:
  import torch
  if not torch.cuda.is_available():
    print("CUDA non disponible dans PyTorch. Installez PyTorch avec CUDA.")
    sys.exit(0)
  # Petit benchmark FP16/BF16 pour vérifier stabilité
  device = "cuda"
  for dtype_name, dtype in [("FP16", torch.float16), ("BF16", torch.bfloat16)]:
    try:
      a = torch.randn(4096, 4096, device=device, dtype=dtype)
      b = torch.randn(4096, 4096, device=device, dtype=dtype)
      for _ in range(50):
        c = torch.mm(a, b)
        torch.cuda.synchronize()
      print(f"{dtype_name}: OK (matmul 4096x4096 x50)")
    except Exception as e:
      print(f"{dtype_name}: ERREUR — {e}")
except ImportError:
  print("PyTorch non installé. Optionnel: pip install torch")
PYEOF
  else
    echo "python3 introuvable. Pour les tests FP16/BF16, installez Python et PyTorch avec CUDA."
  fi
fi

echo ""
echo "Log: $LOG"
