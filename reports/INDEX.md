# Index des rapports et logs — Validation RTX 5060 Ti 16G

Tous les fichiers ci-dessous sont dans `reports/logs/` (chemins relatifs à la racine du dépôt).

## 1. Prérequis / Environnement NVIDIA
| Fichier | Description |
|---------|--------------|
| `01_nvidia_env_*.log` | Sortie complète de la vérification |
| `01_nvidia_env_*.txt` | Résumé (driver, GPU, puissance, température) |

## 2. Tests VRAM (gpu-burn)
| Fichier | Description |
|---------|--------------|
| `02_gpu_burn_90s_*.log` | Run court 90 s à 90 % VRAM (validation) |
| Pour run long (2–4 h) | `./scripts/02_run_gpu_burn.sh 14400 90` |

## 3. Tests intégrité VRAM (cuda_memtest)
| Fichier | Description |
|---------|--------------|
| `03_cuda_memtest_1passes_*.log` | 1 passe complète (tous les tests 0–10) |
| Pour plus de passes | `./scripts/03_run_cuda_memtest.sh 5` |

## 4. Stress + monitoring thermique
| Fichier | Description |
|---------|--------------|
| `04_stress_*s_*.log` | Log gpu-burn (durée en secondes dans le nom) |
| `04_nvidia_smi_stress_*.log` | Échantillons temp / utilisation / puissance toutes les 3 s |

## 5. Bande passante et PCIe
| Fichier | Description |
|---------|--------------|
| `05_bandwidth_pcie_*.log` | Sortie complète du script |
| `05_bandwidth_pcie_*.txt` | Rapport (nvidia-smi -q avec section PCI, bandwidthTest si installé) |

## 6. Simulation charge LLM (Ollama)
| Fichier | Description |
|---------|--------------|
| `06_llm_stress_*.log` | Prompts et réponses du run |
| `06_nvidia_smi_llm_*.log` | Monitoring GPU pendant le run LLM |

## 7. Optionnel (précision, multi-jours)
| Fichier | Description |
|---------|--------------|
| `07_optional_advanced_*.log` | Rappel commandes multi-jours + résultat test PyTorch FP16/BF16 si installé |

---

Convention de nommage : `NN_nom_*_YYYYMMDD_HHMMSS.log` (ou `.txt`). Les horodatages permettent de distinguer plusieurs runs.
