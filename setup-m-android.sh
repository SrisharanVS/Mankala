#!/bin/bash

# SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

mkdir -p android-build && cd android-build

cmake ../external/mankalaengine \
  -DCMAKE_TOOLCHAIN_FILE=$HOME/Android/Sdk/ndk/26.1.10909125/build/cmake/android.toolchain.cmake \
  -DANDROID_ABI=armeabi-v7a \
  -DANDROID_PLATFORM=android-21 \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_RUNTIME_OUTPUT_DIRECTORY=$PWD/bin \
  -DCMAKE_LIBRARY_OUTPUT_DIRECTORY=$PWD/lib \
  -DCMAKE_ARCHIVE_OUTPUT_DIRECTORY=$PWD/lib \
  -DCMAKE_INSTALL_INCLUDEDIR=include \
  -DCMAKE_INSTALL_PREFIX=$PWD \
  -DCMAKE_PREFIX_PATH="/home/maestro/Qt/6.9.0/android_armv7/lib/cmake;/usr/share/ECM/cmake" \
  -DQt6_DIR="/home/maestro/Qt/6.9.0/android_armv7/lib/cmake/Qt6" \
  -DQt6Core_DIR="/home/maestro/Qt/6.9.0/android_armv7/lib/cmake/Qt6Core" \
  -DQt6Test_DIR="/home/maestro/Qt/6.9.0/android_armv7/lib/cmake/Qt6Test" \
  -DECM_DIR="/usr/share/ECM/cmake"

cmake --build .

cmake --install .


