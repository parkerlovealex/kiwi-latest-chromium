#!/usr/bin/env bash
# Configure and build chrome_public_apk (arm64) with a time box.
# A timeout is not a failure: ccache carries progress to the next run.
# Usage: build-apk.sh <work_dir> <build_minutes>
set -uo pipefail

WORK="${1:?work dir required}"
MINUTES="${2:-300}"
export PATH="$WORK/depot_tools:$PATH"
export CCACHE_DIR="${CCACHE_DIR:-$WORK/.ccache}"
# Chromium ccache tuning: same basedir across fresh CI checkouts, and
# sloppiness for header mtimes / time macros / clang modules, so hits
# register instead of recompiling everything each chained run.
export CCACHE_BASEDIR="$WORK"
export CCACHE_SLOPPINESS="include_file_mtime,include_file_ctime,time_macros,modules,pch_defines"
# Default compiler_check=mtime hashes the clang binary's mtime. Chromium's
# clang is fetched fresh every CI run, so its mtime changes every run and
# every cache lookup missed (run #7: 0 hits, cache saved only ~217 MB).
# Hash the compiler content instead: same pinned clang, same hash.
export CCACHE_COMPILERCHECK="content"
export CCACHE_NOHASHDIR="true"
# ccache only caches -fmodules compiles in direct+depend mode (sloppiness
# "modules" alone is not enough). Run #8: 87.47% uncacheable, "Could not
# use modules", only ~277 MiB saved. Depend mode + use_clang_modules=false
# in args/arm64.gn makes compiles cacheable either way.
export CCACHE_DEPEND="true"
mkdir -p "$CCACHE_DIR"
ccache --max-size=9G || true
ccache --zero-stats || true
ccache --show-stats || true

cd "$WORK/src"
mkdir -p out/arm64
cp "$GITHUB_WORKSPACE/args/arm64.gn" out/arm64/args.gn 2>/dev/null || \
  cp "$(dirname "$0")/../args/arm64.gn" out/arm64/args.gn

gn gen out/arm64 || exit 1

echo "Building chrome_public_apk, time box ${MINUTES} minutes"
timeout --signal=TERM "$((MINUTES * 60))" autoninja -C out/arm64 chrome_public_apk
STATUS=$?

ccache --show-stats --verbose || true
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
