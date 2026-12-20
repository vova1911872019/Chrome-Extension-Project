# Native Orion WebUI integration

The version-specific integration slice is stored in orion/native/.

## Integration script

scripts/apply-orion-chromium.ps1 verifies the pinned Chromium commit, copies the Orion HTML/CSS/JS resources, creates the native WebUI controller, registers chrome://orion, and adds its GN dependency.

## Current limitation

This first slice exposes chrome://orion. It does not yet replace Chromium chrome://newtab. The NTP routing change is a separate integration step and must be tested against the pinned source before it is enabled.

## Apply and build

Run in PowerShell after a successful pinned checkout:

```powershell
.\scripts\apply-orion-chromium.ps1
.\scripts\verify-chromium-checkout.ps1
.\scripts\build-chromium.ps1 -Configuration Release
```

The integration is not considered validated until the Windows build succeeds and chrome://orion loads.
