#!/usr/bin/env bash
# Copyright (c) Meta Platforms, Inc. and affiliates.
#
# This source code is licensed under the MIT license found in the
# LICENSE file in the root directory of this source tree.

source common.sh

if [[ ! -d "$PKG_DIR/fbthrift" ]]; then
  git clone https://github.com/facebook/fbthrift
  cd "$PKG_DIR/fbthrift" || die "cd fail"
  if [[ -f "$REPO_BASE_DIR/mcrouter/FBTHRIFT_COMMIT" ]]; then
    FBTHRIFT_COMMIT="$(head -n 1 "$REPO_BASE_DIR/mcrouter/FBTHRIFT_COMMIT")"
    echo "FBTHRIFT_COMMIT file found: using fbthrift commit $FBTHRIFT_COMMIT"
    git checkout "$FBTHRIFT_COMMIT"
  else
    echo "No FBTHRIFT_COMMIT file, using fbthrift HEAD=$(git rev-parse HEAD)"
  fi
fi

mkdir -p "$PKG_DIR/fbthrift/build"
cd "$PKG_DIR/fbthrift/build" || die "cd fbthrift failed"

rm -rf CMakeCache.txt CMakeFiles

CXXFLAGS="$CXXFLAGS -fPIC" \
CPPFLAGS="-I$INSTALL_DIR/include $CPPFLAGS" \
LDFLAGS="-L$INSTALL_DIR/lib $LDFLAGS" \
LD_LIBRARY_PATH="$INSTALL_DIR/lib:$LD_LIBRARY_PATH" \
LD_RUN_PATH="$INSTALL_DIR/lib:$LD_RUN_PATH" \
cmake .. -G Ninja \
  -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR" \
  -DCMAKE_PREFIX_PATH="$INSTALL_DIR" \
  -DCMAKE_INCLUDE_PATH="$INSTALL_DIR/include" \
  -DCMAKE_LIBRARY_PATH="$INSTALL_DIR/lib" \
  -DCMAKE_IGNORE_PREFIX_PATH="/usr/local" \
  -Dfolly_DIR="$INSTALL_DIR/lib/cmake/folly" \
  -Dfizz_DIR="$INSTALL_DIR/lib/cmake/fizz" \
  -Dwangle_DIR="$INSTALL_DIR/lib/cmake/wangle" \
  -Dfmt_DIR="$INSTALL_DIR/lib/cmake/fmt" \
  -DTHRIFT_COMPILER_ONLY=OFF \
  -DTHRIFT_LIB_ONLY=OFF
cmake --build . && cmake --install .

mkdir -p "$INSTALL_DIR/bin"

if [[ -x "$INSTALL_DIR/bin/thrift1" ]]; then
  ln -sf "$INSTALL_DIR/bin/thrift1" "$INSTALL_DIR/bin/thrift"
elif [[ -x "$INSTALL_DIR/bin/thrift" ]]; then
  ln -sf "$INSTALL_DIR/bin/thrift" "$INSTALL_DIR/bin/thrift1"
elif [[ -x "$PKG_DIR/fbthrift/build/bin/thrift1" ]]; then
  ln -sf "$PKG_DIR/fbthrift/build/bin/thrift1" "$INSTALL_DIR/bin/thrift1"
  ln -sf "$INSTALL_DIR/bin/thrift1" "$INSTALL_DIR/bin/thrift"
elif [[ -x "$PKG_DIR/fbthrift/build/bin/thrift" ]]; then
  ln -sf "$PKG_DIR/fbthrift/build/bin/thrift" "$INSTALL_DIR/bin/thrift"
  ln -sf "$INSTALL_DIR/bin/thrift" "$INSTALL_DIR/bin/thrift1"
else
  die "Could not find fbthrift compiler binary (expected thrift1 or thrift)"
fi
