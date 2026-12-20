# Orion Browser — implementation status

Updated: 2026-12-20

## Implemented in the repository

- Native Chromium architecture and a pinned upstream source revision are documented.
- Windows bootstrap checks out Chromium 159.0.8154.108 at exact commit `f26d35916422bec2c3e3f8447eb6ecd068c43095`.
- Build scripts verify the source revision and apply Orion integration before invoking GN/Ninja.
- The Orion new-tab frontend includes Russian UI, Google/Yandex/both search selection, quick links, accent selection and custom wallpaper selection.
- Native WebUI controller and GRIT resource definitions have been added.
- A version-checked integration script registers `chrome://orion`, adds its resource pack to Chromium's developer UI resources, and changes the existing new-tab data source to serve the Orion page.
- A Windows packaging script now creates a ZIP from a successfully built Chromium runtime, includes a separate-profile launcher and writes a SHA-256 checksum.
- A one-command build orchestrator runs bootstrap, pinned checkout, Chromium compilation and ZIP packaging in sequence, with disk-space checks before source download and compilation.
- The build script automatically packages the runtime after a successful build; generated archives are excluded from Git.

## Not yet verified or implemented

- The Chromium source has not been checked out in this environment; no Windows compilation has been run.
- The native WebUI integration and resource repacking have not yet passed GN generation or a C++ build.
- The ZIP packaging script has not yet been exercised against a real Windows Chromium output directory.
- The UI is still a first slice: the Chromium omnibox and tab strip remain stock Chromium UI.
- The frontend's wallpaper/accent preferences currently use localStorage. Profile-backed PrefService storage and a native file picker are still required.
- Parallel search currently relies on two user-initiated window.open calls; browser-process tab creation through a WebUI message handler remains a follow-up.
- Chrome Web Store install flow, extension management UI, CRX validation/import, bookmarks/history/downloads/session restore and custom browser frame are not yet completed.
- No executable, installer or test ZIP has been built or attached yet.

## First test milestone

After a successful local Windows build, `scripts/package-orion.ps1` creates a portable test ZIP in `dist/`. The included launcher uses a dedicated profile at `%LOCALAPPDATA%\\OrionBrowser-TestProfile`, keeping an existing browser profile separate. Run `scripts/make-orion-test.ps1` to perform the build and packaging sequence; follow `docs/TEST_BUILD.md` for the first smoke test.

## Next engineering gate

Run the pinned Windows checkout and build. Resolve any GN/GRIT/C++ integration issues against this exact source revision, then smoke-test the default new-tab route. Only after this gate passes should extension service integration begin.
