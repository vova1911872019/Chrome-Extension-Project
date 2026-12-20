# Orion Browser — preparing the first Windows test archive

This guide describes the first real Chromium-based test build, not a UI mockup.

## Important before starting

The first build downloads the pinned Chromium source and compiles it locally. It can require tens of GB for source and substantially more for build output. The build script refuses to start if the source drive has less than 100 GB free. The checkout script asks for an explicit CHECKOUT confirmation before downloading.

For this first milestone, the browser window frame, tab strip and omnibox are still Chromium's stock UI. Orion's custom page is served as the new-tab page. Chrome Web Store installation and CRX import are not part of this test build yet.

## Build and archive

From the repository folder in Windows PowerShell 5.1:

    .\scripts\bootstrap-chromium.ps1

Type CHECKOUT only if the free-space check and prerequisites are acceptable. After the checkout completes:

    .\scripts\build-chromium.ps1

On success, the build script creates:

- dist\Orion-Test-Win64-159.0.8154.108.zip
- dist\Orion-Test-Win64-159.0.8154.108.zip.sha256

The ZIP contains the executable and runtime files, plus Start-Orion-Test.bat. It uses a separate test profile under %LOCALAPPDATA% and does not overwrite another browser profile.

If packaging needs to be repeated without recompiling:

    .\scripts\package-orion.ps1

## First smoke test

1. Extract the ZIP.
2. Run Start-Orion-Test.bat.
3. Confirm the Orion new-tab page appears.
4. Try Google, Yandex and combined search.
5. Change the accent and wallpaper, then restart and note whether the appearance persists.
6. Open chrome://version and confirm the executable is the test build.
7. Report crashes, missing resources, blank page or console errors before using the browser for anything important.

This is a developer test build, not a production-ready browser. Do not enter passwords or use it for sensitive browsing.
