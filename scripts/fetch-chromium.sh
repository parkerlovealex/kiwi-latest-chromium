#!/usr/bin/env bash
# Fetch a pinned Chromium Android checkout (shallow, no history).
# Usage: fetch-chromium.sh <chromium_version> <work_dir>
set -euo pipefail

VERSION="${1:?chromium version required, e.g. 159.0.8154.112}"
WORK="${2:?work dir required}"

# chromium.googlesource.com rate-limits shared runner IPs (HTTP 429 /
# RESOURCE_EXHAUSTED, seen in run #5). Retry with backoff instead of
# failing the whole run; gclient sync resumes where it left off.
retry() {
  local attempt=1 delay=60
  until "$@"; do
    if [ "$attempt" -ge 5 ]; then
      echo "FAILED after $attempt attempts: $*" >&2
      return 1
    fi
    echo "Attempt $attempt failed (rate limit?); retrying in ${delay}s: $*"
    sleep "$delay"
    attempt=$((attempt + 1))
    delay=$((delay * 2))
    [ "$delay" -gt 300 ] && delay=300
  done
}

mkdir -p "$WORK"
cd "$WORK"

if [ ! -d depot_tools ]; then
  retry git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git
fi
export PATH="$WORK/depot_tools:$PATH"

if [ ! -d src ]; then
  # --no-history keeps the checkout as small as possible.
  fetch --nohooks --no-history android
fi

cd src
retry git fetch --depth 1 origin "refs/tags/${VERSION}:refs/tags/${VERSION}" || true
git checkout "tags/${VERSION}"
cd "$WORK"
# --jobs=4: fewer parallel git remotes, less likely to trip the
# googlesource short-term rate limit than the default fan-out.
retry gclient sync --no-history --shallow -D --jobs=4

echo "Chromium ${VERSION} ready in ${WORK}/src"
df -h .
