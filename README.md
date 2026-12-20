# Orion Browser

Desktop browser project for Windows 10/11, built on Electron and its bundled Chromium engine.

## Current development branch

`browser-development`

## Current scope

This phase focuses only on a usable desktop browser. Android APK catalog/phone companion work is intentionally postponed.

### Implemented in this foundation
- Chromium-based web content with multiple tabs.
- Address bar, Google search, back/forward/reload.
- Bookmarks and browsing history stored locally in the browser profile.
- Light and dark themes.
- Optional interface sounds generated locally.
- Download events and dedicated download folder.
- Extension manager: load unpacked extensions and import local CRX2/CRX3 packages.
- Manual proxy configuration, system proxy and direct modes.
- Windows NSIS installer configuration.

## Run from source

1. Install Node.js LTS (includes npm).
2. Clone this repository and switch to `browser-development`.
3. Run `npm install`.
4. Run `npm start`.

## Build Windows installer

Run `npm run dist`. Output is written to `release/`.

## Important technical notes

- Electron embeds Chromium but is not Google Chrome. Some Chrome APIs and extensions may not work.
- Chrome Web Store's native installation flow is not provided by Electron. Orion opens the store externally; extensions can be loaded from an unpacked folder or imported from a local CRX package.
- CRX import extracts the ZIP payload and loads it with Electron. This initial implementation does not independently verify publisher signatures. Only install extensions from sources you trust.
- Proxy controls are not a VPN. A real VPN requires a secure tunnel provider/client and operating-system network integration.
- This is an early development build. Do not yet use it as the only browser for sensitive accounts.

## Roadmap

1. Harden tab lifecycle, navigation permissions, popup handling, session isolation and crash recovery.
2. Add robust bookmarks/history/download manager UI and import/export.
3. Improve extension compatibility and extension toolbar/popup handling.
4. Add optional VPN provider integration.
5. Accessibility, keyboard navigation, update mechanism, signing and automated Windows builds.
6. Performance, privacy controls, tests and release packaging.