# Native Orion WebUI integration

The version-specific integration slice is stored in `orion/native/`.

## Integration script

`scripts/apply-orion-chromium.ps1` verifies the pinned Chromium commit, copies the Orion HTML/CSS/JS resources, creates the native WebUI controller, registers `chrome://orion`, adds the GN dependencies, and repacks the Orion resource bundle into Chromium's developer UI resources.

It also changes the existing New Tab Page data source to serve Orion's HTML/CSS/JS. The browser's normal new-tab navigation therefore continues to use Chromium's existing tab lifecycle while displaying the Orion page.

## Scope and limitations

- The first implementation keeps Chromium's existing omnibox, tab strip, browser frame, profiles, permissions, downloads and extension service.
- The custom page supplies the central search field and quick links; the omnibox remains Chromium-owned.
- The parallel search currently opens two result pages from the page's user-initiated action. A later native message bridge can make tab creation fully controlled by the browser process.
- Profile-backed wallpaper and appearance settings still need a native PrefService bridge; the current frontend preference storage is a prototype.
- The custom native resource registration and NTP override have not yet been compiled or runtime-tested.

## Apply and build

Run in PowerShell after a successful pinned checkout:

```powershell
.\scripts\apply-orion-chromium.ps1
.\scripts\verify-chromium-checkout.ps1
.\scripts\build-chromium.ps1 -Configuration Release
```

The integration is not considered validated until the Windows build succeeds and the Orion page loads from the normal new-tab action.
