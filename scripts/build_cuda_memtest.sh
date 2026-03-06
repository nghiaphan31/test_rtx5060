#!/usr/bin/env bash
# Build cuda_memtest (CMake). À lancer depuis la racine du dépôt.
# Usage: ./scripts/build_cuda_memtest.sh
# Prérequis: cmake, CUDA toolkit (nvcc). Pour RTX 5060 Ti: sm_90 (Blackwell).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CUDA_MEMTEST_SRC="${CUDA_MEMTEST_SRC:-$REPO_ROOT/cuda_memtest}"

if [[ ! -d "$CUDA_MEMTEST_SRC" ]]; then
  echo "Source cuda_memtest introuvable: $CUDA_MEMTEST_SRC"
  echo "Faites: git clone https://github.com/ComputationalRadiationPhysics/cuda_memtest.git $CUDA_MEMTEST_SRC"
  exit 1
fi

BUILD_DIR="$CUDA_MEMTEST_SRC/build"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# RTX 5060 Ti = architecture Blackwell, typiquement sm_90 (à ajuster si besoin)
CMAKE_ARCH="${CMAKE_CUDA_ARCHITECTURES:-90}"
echo "Configuration CMake avec CUDA architectures: $CMAKE_ARCH"
cmake -DCMAKE_CUDA_ARCHITECTURES="$CMAKE_ARCH" ..
make -j"$(nproc)"

echo "Build terminé. Binaire: $BUILD_DIR/cuda_memtest"
