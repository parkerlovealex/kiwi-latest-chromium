# Kiwi on latest Chromium

Building Kiwi Browser's features from source on the latest stable Chromium,
compiled by us — no downloaded ready-made APK.

- Base: Chromium **159.0.8154.112** (latest stable, pinned; see `AUDIT.md`)
- Source reference: Kiwi `src.next` overlay (Chromium 105-era), ported as
  small patches in `patches/`, never copied wholesale.
- Build: GitHub Actions public runner (4 vCPU / 16 GB), chained resumable
  runs with ccache, arm64 `chrome_public_apk`.
- Status: **Stage 1 — stock build proof.** No APK claimed until a run
  finishes and the APK is verified and phone-tested.

Run it: Actions → "Build Chromium APK (arm64)" → Run workflow.
If a run ends with `BUILD_INCOMPLETE`, run it again; ccache carries progress.
