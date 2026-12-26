#!/usr/bin/env bash
# Build libcompanion_whisper.so — whisper.cpp (CPU + Vulkan) statically linked
# behind the wm_* shim — for arm64-v8a, and drop it into jniLibs.
#
# Host prerequisites (macOS):
#   brew install shaderc spirv-headers   # modern glslc (NDK's 2022.3 is too
#                                        # old for coopmat shaders) + headers
#   <repo>/third_party/whisper.cpp       # pinned v1.9.2 (same as iOS + server)
#   <repo>/third_party/Vulkan-Headers    # NDK sysroot has C headers only,
#                                        # ggml-vulkan needs vulkan.hpp
#
# Notes from the Adreno research (Oct 2026):
#   * GGML_NATIVE must be OFF (ON bakes -march=native → SIGILL off-host).
#   * 16KB page alignment is mandatory for Play (NDK r28 defaults to it;
#     the explicit linker flags make it visible/verifiable).
#   * OpenCL backend is NOT built: ggml's Adreno OpenCL path excludes A6x
#     phone/tablet drivers (Tab S7+ = Adreno 650) and trips encoder asserts
#     even on supported parts.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)" # app/
THIRD_PARTY="$(cd "$ROOT/../third_party" && pwd)"
NDK=/opt/homebrew/share/android-commandlinetools/ndk/28.2.13676358
SDK_CMAKE_BIN="$(echo /opt/homebrew/share/android-commandlinetools/cmake/*/bin | tr ' ' '\n' | sort | tail -1)"
export PATH="$SDK_CMAKE_BIN:$PATH" # ninja

API=24
ABI=arm64-v8a
TOOLCHAIN_BIN="$NDK/toolchains/llvm/prebuilt/darwin-x86_64/bin"
SYSROOT_LIB="$NDK/toolchains/llvm/prebuilt/darwin-x86_64/sysroot/usr/lib/aarch64-linux-android/$API"
BUILD="$ROOT/build/android-whisper-vk"
JNILIBS="$ROOT/android/app/src/main/jniLibs/$ABI"

cmake -G Ninja -B "$BUILD" -S "$THIRD_PARTY/whisper.cpp" \
  -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI="$ABI" \
  -DANDROID_PLATFORM=android-$API \
  -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_SHARED_LIBS=OFF \
  -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DGGML_VULKAN=ON \
  -DVulkan_INCLUDE_DIR="$THIRD_PARTY/Vulkan-Headers/include" \
  -DVulkan_LIBRARY="$SYSROOT_LIB/libvulkan.so" \
  -DVulkan_GLSLC_EXECUTABLE=/opt/homebrew/bin/glslc \
  -DSPIRV-Headers_DIR=/opt/homebrew/share/cmake/SPIRV-Headers \
  -DCMAKE_CXX_FLAGS="-isystem /opt/homebrew/opt/spirv-headers/include" \
  -DGGML_OPENMP=OFF \
  -DGGML_NATIVE=OFF \
  -DWHISPER_BUILD_TESTS=OFF \
  -DWHISPER_BUILD_EXAMPLES=OFF \
  -DWHISPER_BUILD_SERVER=OFF

cmake --build "$BUILD" -j

# Collect the static archives (layout varies slightly across versions).
ARCHIVES=()
for name in libwhisper.a libggml.a libggml-base.a libggml-cpu.a libggml-vulkan.a; do
  found="$(find "$BUILD" -name "$name" | head -1)"
  [ -n "$found" ] || { echo "missing $name"; exit 1; }
  ARCHIVES+=("$found")
done

mkdir -p "$JNILIBS"
# Compile the shim as C (clang++ would mangle the wm_* exports).
"$TOOLCHAIN_BIN/aarch64-linux-android$API-clang" \
  -c -fPIC -O2 \
  -I "$THIRD_PARTY/whisper.cpp/include" \
  -I "$THIRD_PARTY/whisper.cpp/ggml/include" \
  -o "$BUILD/whisper_android_shim.o" \
  "$ROOT/tool/android_whisper/whisper_android_shim.c"
"$TOOLCHAIN_BIN/aarch64-linux-android$API-clang++" \
  -shared -fPIC \
  -o "$JNILIBS/libcompanion_whisper.so" \
  "$BUILD/whisper_android_shim.o" \
  -Wl,--start-group "${ARCHIVES[@]}" -Wl,--end-group \
  -static-libstdc++ \
  -lvulkan -llog -lm \
  -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384 \
  -Wl,--gc-sections

"$TOOLCHAIN_BIN/llvm-strip" --strip-unneeded "$JNILIBS/libcompanion_whisper.so"

# Verify 16KB alignment (want: align 2**14).
"$TOOLCHAIN_BIN/llvm-objdump" -p "$JNILIBS/libcompanion_whisper.so" |
  grep -A1 LOAD | grep align | sort -u
ls -lh "$JNILIBS/libcompanion_whisper.so"
