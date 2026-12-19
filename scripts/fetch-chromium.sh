#!/usr/bin/env bash
# Fetch a pinned Chromium Android checkout (shallow, no history).
# Usage: fetch-chromium.sh <chromium_version> <work_dir>
set -euo pipefail

VERSION="${1:?chromium version required, e.g. 159.0.8154.112}"
WORK="${2:?work dir required}"

mkdir -p "$WORK"
cd "$WORK"

if [ ! -d depot_tools ]; then
  git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git
fi
export PATH="$WORK/depot_tools:$PATH"

if [ ! -d src ]; then
  # --no-history keeps the checkout as small as possible.
  fetch --nohooks --no-history android
fi

cd src
git fetch --depth 1 origin "refs/tags/${VERSION}:refs/tags/${VERSION}" || true
git checkout "tags/${VERSION}"
cd "$WORK"
gclient sync --no-history --shallow -D

echo "Chromium ${VERSION} ready in ${WORK}/src"
df -h .
