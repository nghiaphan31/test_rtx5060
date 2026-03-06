# Dépendances pour les tests GPU

Exécuter les commandes **une par une** (éviter de copier-coller tout le fichier d’un coup).

---

## 1. gpu-burn (déjà installé) — librairie manquante

Le paquet `gpu-burn` exige **libcublas.so.12**. À installer :

```bash
sudo apt install libcublas12
```

Ensuite le test gpu-burn fonctionne :

```bash
cd ~/PROJECTS_WITH_ALBERT/test_rtx5060
./scripts/02_run_gpu_burn.sh 90 90
```

---

## 2. cuda_memtest — compilation avec CMake

Il n’y a **pas de Makefile** à la racine : le projet utilise **CMake**. Depuis la racine du dépôt :

```bash
cd ~/PROJECTS_WITH_ALBERT/test_rtx5060/cuda_memtest
```

Puis :

```bash
mkdir -p build
```

```bash
cd build
```

```bash
cmake -DCMAKE_CUDA_ARCHITECTURES=90 ..
```

(90 = architecture pour RTX 5060 Ti / Blackwell. Si erreur, essayer `89` ou `92`.)

Puis :

```bash
make -j$(nproc)
```

Le binaire sera dans `cuda_memtest/build/cuda_memtest`. Les scripts du dépôt le trouvent automatiquement.

**Prérequis** : `cmake`, `nvcc` (CUDA toolkit). Si besoin :

```bash
sudo apt install cmake build-essential
```

---

## Résumé rapide

| Étape | Commande |
|--------|----------|
| CMake (pour cuda_memtest) | `sudo apt install cmake build-essential` |
| Lib pour gpu-burn | `sudo apt install libcublas12` |
| Build cuda_memtest | `cd ~/PROJECTS_WITH_ALBERT/test_rtx5060/cuda_memtest && mkdir -p build && cd build && cmake -DCMAKE_CUDA_ARCHITECTURES=90 .. && make -j$(nproc)` |

(La deuxième ligne peut être exécutée en une fois.)
