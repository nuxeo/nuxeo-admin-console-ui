#!/usr/bin/env bash
# Checks a built Admin Console Marketplace package before it is tagged or uploaded: the zip exists, and its
# package.xml has the expected package version and the expected target-platform range (23.x: [2023,),
# 25.x: [2025,), 27.x: [2027,)). Fails the job otherwise, so a package built for the wrong LTS line never
# reaches Connect.
#
# Usage: verify-package.sh <package zip> <expected package version> <expected target-platform range>
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 <package zip> <expected package version> <expected target-platform range>" >&2
  exit 2
fi

ZIP="$1"
EXPECTED_VERSION="$2"
EXPECTED_RANGE="$3"

if [[ ! -f "$ZIP" ]]; then
  echo "::error::Package $ZIP not found"
  exit 1
fi

PACKAGE_XML=$(unzip -p "$ZIP" package.xml)
VERSION=$(sed -n 's/.*<package [^>]*version="\([^"]*\)".*/\1/p' <<< "$PACKAGE_XML" | head -n 1)
PLATFORM_NAME=$(sed -n '/<target-platform>/,/<\/target-platform>/ s/.*<name>\(.*\)<\/name>.*/\1/p' <<< "$PACKAGE_XML")
PLATFORM_RANGE=$(sed -n '/<target-platform>/,/<\/target-platform>/ s/.*<version>\(.*\)<\/version>.*/\1/p' <<< "$PACKAGE_XML")

echo "$ZIP: version=$VERSION, target platform=$PLATFORM_NAME $PLATFORM_RANGE"

STATUS=0
if [[ "$VERSION" != "$EXPECTED_VERSION" ]]; then
  echo "::error::Package version is '$VERSION', expected '$EXPECTED_VERSION'"
  STATUS=1
fi
if [[ "$PLATFORM_RANGE" != "$EXPECTED_RANGE" ]]; then
  echo "::error::Target platform range is '$PLATFORM_RANGE', expected '$EXPECTED_RANGE'"
  STATUS=1
fi
if [[ -z "$PLATFORM_NAME" || "$PLATFORM_NAME" == *@* ]]; then
  echo "::error::Target platform name '$PLATFORM_NAME' was not filled in by the build"
  STATUS=1
fi
exit $STATUS
