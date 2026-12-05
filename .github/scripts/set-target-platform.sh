#!/usr/bin/env bash
# Writes an LTS line's target-platform range (23.x: [2023,), 25.x: [2025,), 27.x: [2027,)) into the
# nuxeoadmin.target.platform property of the package POM. Release jobs run it in their version-update step,
# before the build and the release commit, so the tag holds the range its package was built with and a plain
# `mvn package` on the tag rebuilds the same package.xml. Fails if the property is missing or not updated.
#
# Usage: set-target-platform.sh <target-platform range>
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <target-platform range>" >&2
  exit 2
fi

RANGE="$1"
POM=nuxeo-admin-console-package/pom.xml

if [[ ! "$RANGE" =~ ^[[(][0-9.]*,[0-9.]*[])]$ ]]; then
  echo "::error::'$RANGE' is not a version range such as [2025,)"
  exit 1
fi

# Through a temporary file rather than `sed -i`, whose syntax differs between GNU and BSD sed.
sed -e "s|<nuxeoadmin.target.platform>[^<]*</nuxeoadmin.target.platform>|<nuxeoadmin.target.platform>${RANGE}</nuxeoadmin.target.platform>|" \
  "$POM" > "$POM.tmp"
mv "$POM.tmp" "$POM"

if ! grep -qF "<nuxeoadmin.target.platform>${RANGE}</nuxeoadmin.target.platform>" "$POM"; then
  echo "::error::Could not set nuxeoadmin.target.platform to ${RANGE} in $POM"
  exit 1
fi
echo "$POM: nuxeoadmin.target.platform=${RANGE}"
