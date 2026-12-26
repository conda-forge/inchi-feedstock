#!/bin/bash
set -euxo pipefail

cmake ${CMAKE_ARGS} -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DBUILD_TESTING=OFF
cmake --build build --parallel "${CPU_COUNT}"
cmake --install build
