# Chromium source pin

Orion currently pins upstream Chromium tag **159.0.8154.108** at commit
`f26d35916422bec2c3e3f8447eb6ecd068c43095`.

The pin is recorded in `chromium-version.json`. The bootstrap script checks out
Chromium with depot_tools and then runs `gclient sync --revision src@<commit>`.
It verifies the resulting `src` HEAD before reporting success.

This is a reproducible starting point, not a claim that the source has been
downloaded or built. Update the pin only after reviewing upstream security
updates, compatibility and the corresponding patch series.
