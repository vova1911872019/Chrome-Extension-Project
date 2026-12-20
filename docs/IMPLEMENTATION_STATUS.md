# Orion Browser — implementation status

Updated: 2026-12-20

## Implemented in this repository

- Native Chromium direction and architecture are documented.
- Windows bootstrap and build entry-point scripts are present.
- First Orion new-tab frontend slice has been added:
  - Russian-language home page.
  - Google, Yandex and parallel search selection.
  - Quick links.
  - Graphite theme with violet/blue accents.
  - Accent selection and custom wallpaper selection.
- Search provider defaults are described in `orion/config/search-providers.json`.
- Chromium WebUI integration requirements are documented in `docs/CHROMIUM_INTEGRATION.md`.

## Not yet implemented or verified

- The frontend has not yet been registered as a Chromium WebUI or wired to the browser's native tab/navigation APIs.
- Search currently uses ordinary page navigation and browser popup behaviour; native two-tab creation is still required.
- Appearance preferences currently use browser-page localStorage as a frontend prototype. Final persistence must use Chromium profile preferences.
- Extension service integration, Chrome Web Store installation, CRX validation/import, bookmarks/history/downloads/session restore and native browser chrome are not yet implemented.
- No Chromium source checkout has been downloaded, no Windows build has been run, and no Orion executable exists yet.

## Next engineering gate

Pin an immutable Chromium source revision, then create and apply a version-specific patch series for the Orion WebUI registration, profile-backed preference bridge and new-tab routing. Do not claim native integration until a Windows build compiles and launches the page.
