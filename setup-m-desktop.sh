#!/bin/bash

# SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

mkdir -p desktop-build && cd desktop-build

cmake ../external/mankalaengine \
  -DCMAKE_INSTALL_PREFIX=$PWD \
  -DCMAKE_INSTALL_INCLUDEDIR=include \
  -DCMAKE_INSTALL_LIBDIR=lib \
  -DCMAKE_RUNTIME_OUTPUT_DIRECTORY=$PWD/bin \
  -DCMAKE_LIBRARY_OUTPUT_DIRECTORY=$PWD/lib \
  -DCMAKE_ARCHIVE_OUTPUT_DIRECTORY=$PWD/lib \
  -DBUILD_EXAMPLES=OFF

cmake --build .

# Install only the library and CMake config files
cmake --install .



