#!/usr/bin/env bash
# Copyright (c) Meta Platforms, Inc. and affiliates.
#
# This source code is licensed under the MIT license found in the
# LICENSE file in the root directory of this source tree.

source common.sh

if [[ ! -d wangle ]]; then
  git clone https://github.com/facebook/wangle
  cd "$PKG_DIR/wangle" || die "cd fail"
  if [[ -f "$REPO_BASE_DIR/mcrouter/WANGLE_COMMIT" ]]; then
    WANGLE_COMMIT="$(head -n 1 "$REPO_BASE_DIR/mcrouter/WANGLE_COMMIT")"
    echo "WANGLE_COMMIT file found: using wangle commit $WANGLE_COMMIT"
    git checkout "$WANGLE_COMMIT"
  else
    echo "No WANGLE_COMMIT file, using wangle HEAD=$(git rev-parse HEAD)"
  fi
fi

cd "$PKG_DIR/wangle/wangle/" || die "cd fail"

rm -rf CMakeCache.txt CMakeFiles

CPPFLAGS="-I$INSTALL_DIR/include $CPPFLAGS" \
LDFLAGS="-L$INSTALL_DIR/lib $LDFLAGS" \
LD_LIBRARY_PATH="$INSTALL_DIR/lib:$LD_LIBRARY_PATH" \
LD_RUN_PATH="$INSTALL_DIR/lib:$LD_RUN_PATH" \
cmake . -G Ninja \
  -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR" \
  -DCMAKE_PREFIX_PATH="$INSTALL_DIR" \
  -DCMAKE_IGNORE_PREFIX_PATH="/usr/local" \
  -Dfolly_DIR="$INSTALL_DIR/lib/cmake/folly" \
  -Dfizz_DIR="$INSTALL_DIR/lib/cmake/fizz" \
  -Dfmt_DIR="$INSTALL_DIR/lib/cmake/fmt" \
  -DBUILD_TESTS=OFF
cmake --build . && cmake --install .
