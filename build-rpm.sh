#!/usr/bin/env bash
set -e
NAME="cf20-touch-mode"
VERSION="0.1"
SRC_DIR="$(pwd)/src"
BUILD_DIR="$(pwd)/build"

rm -rf "$BUILD_DIR" *.rpm
mkdir -p "$BUILD_DIR"/{SOURCES,SPECS,RPMS,SRPMS,BUILD}
mkdir -p "$BUILD_DIR/$NAME-$VERSION"

cp -r $SRC_DIR/* "$BUILD_DIR/$NAME-$VERSION/"
tar czf "$BUILD_DIR/SOURCES/$NAME-$VERSION.tar.gz" -C "$BUILD_DIR" "$NAME-$VERSION"
rm -rf "$BUILD_DIR/$NAME-$VERSION"

rpmbuild --define "_topdir $BUILD_DIR" -bb cf20-touch-mode.spec
find "$BUILD_DIR/RPMS" -name "*.rpm" -exec cp -v {} . \;
