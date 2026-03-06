# Scripts de validation GPU RTX 5060 Ti 16G

Scripts à lancer depuis la racine du dépôt (`test_rtx5060`) ou en indiquant le chemin des logs.

## Dépendances

- **NVIDIA** : driver propriétaire, CUDA (pour gpu-burn, cuda_memtest, bandwidthTest).
- **gpu-burn** : `sudo apt install gpu-burn` ou [GitHub wilicc/gpu-burn](https://github.com/wilicc/gpu-burn).
- **cuda_memtest** : à compiler depuis [ComputationalRadiationPhysics/cuda_memtest](https://github.com/ComputationalRadiationPhysics/cuda_memtest).
- **Ollama** (pour le test LLM) : [ollama.com](https://ollama.com).

## Ordre recommandé

1. `01_check_nvidia_env.sh` — Vérification drivers et paramètres GPU.
2. `02_run_gpu_burn.sh` — Test VRAM court puis long (2–4 h).
3. `03_run_cuda_memtest.sh` — Test intégrité VRAM (plusieurs passes).
4. `04_stress_with_monitoring.sh` — Stress prolongé + logs thermiques.
5. `05_bandwidth_pcie.sh` — Bande passante et config PCIe.
6. `06_llm_stress.sh` — Charge LLM prolongée (Ollama).

## Sorties

Les logs et rapports sont écrits dans `reports/logs/` (chemins relatifs à la racine du dépôt).
