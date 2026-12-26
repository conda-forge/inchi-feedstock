set -euxo pipefail

# Build the upstream subprojects directly, without configuring the root
# project (which downloads GoogleTest).
cmake ${CMAKE_ARGS:-} -S INCHI-1-SRC/INCHI_EXE/inchi-1/src -B build-cli -G Ninja \
    -DCMAKE_BUILD_TYPE=Release
cmake ${CMAKE_ARGS:-} -S INCHI-1-SRC/INCHI_API/libinchi/src -B build-lib -G Ninja \
    -DCMAKE_BUILD_TYPE=Release
cmake --build build-cli --parallel "${CPU_COUNT}"
cmake --build build-lib --parallel "${CPU_COUNT}"

if [[ "${target_platform}" == win-* ]]; then
    prefix="${LIBRARY_PREFIX//\\//}"
    mkdir -p "${prefix}/bin" "${prefix}/lib" "${prefix}/include/inchi"
    cp build-cli/bin/inchi-1.exe build-lib/bin/inchi.dll "${prefix}/bin/"
    cp build-lib/lib/static/inchi.lib "${prefix}/lib/"
else
    prefix="${PREFIX}"
    mkdir -p "${prefix}/bin" "${prefix}/lib" "${prefix}/include/inchi"
    cp build-cli/bin/inchi-1 "${prefix}/bin/"
    if [[ "${target_platform}" == osx-* ]]; then
        cp build-lib/lib/libinchi.dylib "${prefix}/lib/"
    else
        cp build-lib/lib/libinchi.so "${prefix}/lib/"
    fi
fi
cp INCHI-1-SRC/INCHI_BASE/src/*.h INCHI-1-SRC/INCHI_API/libinchi/src/*.h "${prefix}/include/inchi/"
