# Orion Browser — architecture

## Product decision

Orion is a desktop browser built from the Chromium browser source tree (the `//chrome` browser layer), not Electron, Qt WebEngine, or CEF. This is the selected direction because the product requires a real browser extension subsystem and a Chromium-based UI that we can customize.

The existing Electron prototype is retained on `browser-development` as a reference only. It is not part of the new runtime.

## Required subsystems

- Chromium browser process, profiles, navigation, tabs, permissions and downloads.
- Chromium extension service and extension management UI.
- Chrome Web Store navigation and install flow, subject to the store's current policies and Chromium's supported install path.
- Local CRX import with signature/package validation and explicit permission review. Never silently unpack and execute an arbitrary CRX.
- Search provider configuration: Google, Yandex, and a parallel mode that opens both result pages in separate tabs.
- Orion-owned new-tab page and browser chrome, retaining the established visual direction without copying Opera GX.
- Profile-backed settings for wallpaper, theme, interface sounds, bookmarks, history and session restore.

## Extension compatibility promise

Target compatibility is Chromium's supported extension APIs and Manifest V3. Do not claim that every Chrome Web Store item works: extensions may depend on Google-only services, private APIs, browser branding, or platform-specific capabilities. Maintain an explicit compatibility test list and test real installs from the store.

The store install flow must be tested in an actual Windows build before describing it as working. Store policy, account sign-in requirements, and Chromium branding/distribution constraints must be reviewed before release.

## CRX import

Treat CRX as a signed extension package, not a ZIP file. Validate the CRX format and signature using Chromium's extension installation machinery. Show extension identity, requested permissions and source to the user. Reject malformed packages and packages that cannot be validated. Do not bypass Windows/Chromium security policy with registry hacks or silent command-line flags.

## Build strategy

Chromium is a very large source project. The repository stores Orion-owned source, patches, scripts and build configuration only; it must not store a full Chromium checkout, build output, SDKs, or installer binaries. The build pipeline checks out a pinned Chromium revision separately and applies Orion patches.

A reproducible build requires:
1. A pinned Chromium revision and matching depot_tools.
2. Windows 10/11 x64 build dependencies and Visual Studio C++ toolchain.
3. GN configuration and Orion patch series.
4. Automated build and smoke tests.
5. Extension-store and CRX integration tests on a real Windows build.

## Current status

This branch currently contains planning and bootstrap infrastructure only. No new browser executable exists yet. Do not label a build as ready until it has completed and passed the tests above.
