# Orion Browser — preparing the first Windows test archive

This guide describes the first real Chromium-based test build, not a UI mockup.

## Important before starting

The first build downloads the pinned Chromium source and compiles it locally. The complete workflow requires at least 100 GB free on the workspace drive. The one-command script checks this before downloading anything.

A supported Visual Studio 2022 installation with the Desktop development with C++ workload and MSVC x64/x86 tools is required. The script checks for the compiler tools before starting the Chromium checkout. If missing, install the free Visual Studio Community or Build Tools with that workload first.

For this first milestone, the browser window frame, tab strip and omnibox are still Chromium's stock UI. Orion's custom page is served as the new-tab page. Chrome Web Store installation and CRX import are not part of this test build yet.

## Build and archive

Open Windows PowerShell 5.1 in the repository folder and run this single script:

    .\scripts\make-orion-test.ps1

If Chromium source is not present, the script asks you to type CHECKOUT before downloading it. If source is already present, it reuses it and proceeds to build. It uses two parallel build jobs by default to limit memory pressure.

On success, the script creates:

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
