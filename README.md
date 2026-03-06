## Projet de validation RTX 5060 Ti 16G pour LLM locaux

Ce dépôt contient tout ce qui concerne les tests matériels approfondis de la carte **RTX 5060 Ti 16G** afin de valider sa fiabilité pour faire tourner des modèles LLM localement sur le long terme.

### Structure

- `scripts/` : scripts de test et d’automatisation (VRAM, stress, bande passante, scénarios LLM, etc.).
- `reports/` : rapports et artefacts de test.
  - `reports/logs/` : logs bruts des outils (`gpu-burn`, `cuda_memtest`, `nvidia-smi`, benchmarks, etc.).
- [reports/INDEX.md](reports/INDEX.md) : index des rapports et logs (quel fichier pour quel test).
- [DEPENDENCIES.md](DEPENDENCIES.md) : installation de **gpu-burn** (libcublas12) et compilation de **cuda_memtest** (CMake).

### Objectif

- Vérifier l’intégrité de la VRAM.
- Tester la stabilité sous charge lourde et prolongée.
- Mesurer les performances de base (bande passante, PCIe, thermiques).
- Simuler un usage réel avec des runtimes LLM locaux.

