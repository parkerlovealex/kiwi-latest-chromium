# Audit — Kiwi on latest Chromium (2026-12-19)

## Karn's order
Build the app from source, do not download a ready APK. One job only.
Use the latest Chromium version.

## What was uploaded
- `src.next-14310011181` — Kiwi Browser src.next, tag/run 14310011181, commit 32dfc33.
- 8,676 files in the zip (8,313 files after extract, ~113 MB): only the files
  Kiwi changed, replicated over a Chromium checkout. Not a full Chromium tree,
  not a Gradle project.
- `CHROMIUM_VERSION` / `chrome/VERSION` in the overlay: **105.0.5195.24**.
  The overlay code is Chromium 105-era (2022). The 137.0.7337.0 shown by the
  last Kiwi release was a raised version/user-agent, not a 137 engine.
- Its own workflows cannot build for us: `build_apk.yml` calls Kiwi's private
  build server with a `BUILD_KEY` secret; the release workflow pulls a build
  cache from private storage with secret keys.

## Latest Chromium (checked 2026-12-19)
- Stable: **159.0.8154.112** (Android, 17 Dec 2026).
- 160.0.8195.60 was rolling out to a small percentage on Android (16 Dec 2026).
- Pin for this build: **159.0.8154.112** (latest full stable). Move the pin
  forward once the pipeline is proven.

## The real work
105 -> 159 is 54 major versions. Copying the overlay files onto Chromium 159
will not compile. Kiwi's features must be ported as small patches on top of
stock Chromium 159, in this order:

1. **Stock proof** — Chromium 159 arm64 `chrome_public_apk` builds and installs.
2. **Identity** — app name, package, icon, signing key (Karn picks name/package).
3. **Extensions** — `enable_extensions=true` plus the Android extension UI and
   install path (Web Store / .crx / .zip), Kiwi's core feature. Modern Chromium
   already carries desktop-Android extension code; port Kiwi's missing pieces.
4. **Kiwi extras, one by one** — only what Karn picks (bottom toolbar, night
   mode, devtools, ad hiding, etc.), each with a phone-tested candidate.

## Where it compiles
- This VM: 7.8 GB RAM total, 78 GB free disk, shared CPU. Chromium needs
  >16 GB RAM recommended and at least 100 GB free disk. Not here.
- Karn's laptop: i5, 16 GB RAM, 50 GB free. Disk too small, main laptop.
- **GitHub Actions, public repo**: 4 vCPU / 16 GB RAM free, ~86 GB free disk
  measured on the runner volume, 6-hour job limit. A full build is roughly
  5.5–7 hours on 4 vCPU, so the workflow builds in chained, resumable runs
  with a ccache that carries over between runs. No cost.
- Private repo runners are half the size (2 vCPU / 8 GB) — the build repo must
  be public, or this does not work for free.

## Decisions only Karn can make
1. GitHub account for the public build repo: `SudiptoKumar` or `parkerlovealex`.
2. App name + package (keep Kiwi name for personal use, or own brand).
3. Which Kiwi extras after extensions.
