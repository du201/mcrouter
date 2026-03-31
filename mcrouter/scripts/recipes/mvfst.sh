#!/usr/bin/env bash
# Copyright (c) Meta Platforms, Inc. and affiliates.
#
# This source code is licensed under the MIT license found in the
# LICENSE file in the root directory of this source tree.

source common.sh

if [ ! -d "$PKG_DIR/mvfst" ]; then
    git clone https://github.com/facebook/mvfst.git "$PKG_DIR/mvfst"
fi

cd "$PKG_DIR/mvfst" || die "cd fail"

rm -rf CMakeCache.txt CMakeFiles

CPPFLAGS="-I$INSTALL_DIR/include $CPPFLAGS" \
LDFLAGS="-L$INSTALL_DIR/lib $LDFLAGS" \
LD_LIBRARY_PATH="$INSTALL_DIR/lib:$LD_LIBRARY_PATH" \
LD_RUN_PATH="$INSTALL_DIR/lib:$LD_RUN_PATH" \
cmake . \
    -G Ninja \
    -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR" \
    -DCMAKE_PREFIX_PATH="$INSTALL_DIR" \
    -DCMAKE_IGNORE_PREFIX_PATH="/usr/local" \
    -Dfolly_DIR="$INSTALL_DIR/lib/cmake/folly" \
    -Dfizz_DIR="$INSTALL_DIR/lib/cmake/fizz" \
    -Dwangle_DIR="$INSTALL_DIR/lib/cmake/wangle" \
    -Dfmt_DIR="$INSTALL_DIR/lib/cmake/fmt" \
    -DBUILD_TESTS=OFF
cmake --build . && cmake --install .
