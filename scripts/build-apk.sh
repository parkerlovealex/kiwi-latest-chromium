#!/usr/bin/env bash
# Configure and build chrome_public_apk (arm64) with a time box.
# A timeout is not a failure: ccache carries progress to the next run.
# Usage: build-apk.sh <work_dir> <build_minutes>
set -uo pipefail

WORK="${1:?work dir required}"
MINUTES="${2:-300}"
export PATH="$WORK/depot_tools:$PATH"
export CCACHE_DIR="${CCACHE_DIR:-$WORK/.ccache}"
mkdir -p "$CCACHE_DIR"
ccache --max-size=9G || true

cd "$WORK/src"
mkdir -p out/arm64
cp "$GITHUB_WORKSPACE/args/arm64.gn" out/arm64/args.gn 2>/dev/null || \
  cp "$(dirname "$0")/../args/arm64.gn" out/arm64/args.gn

gn gen out/arm64 || exit 1

echo "Building chrome_public_apk, time box ${MINUTES} minutes"
timeout --signal=TERM "$((MINUTES * 60))" autoninja -C out/arm64 chrome_public_apk
STATUS=$?

ccache --show-stats || true
df -h .

APK="out/arm64/apks/ChromePublic.apk"
if [ -f "$APK" ]; then
  echo "APK_READY $APK"
  ls -lh "$APK"
  exit 0
fi
if [ "$STATUS" -eq 124 ]; then
  echo "BUILD_INCOMPLETE time box reached; rerun to continue from ccache"
  exit 0
fi
echo "BUILD_FAILED status=$STATUS"
exit "$STATUS"
