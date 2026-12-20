# Orion UI → Chromium integration

This document separates the Orion-owned UI from Chromium-owned browser services.

## New-tab page

The first UI slice lives in `orion/ui/newtab/`:
- `index.html`: Russian new-tab structure and controls.
- `orion.css`: dark graphite / violet-blue visual system, responsive layout, restrained translucency.
- `orion.js`: Google, Yandex and parallel search; accent and wallpaper preferences.

This is a frontend slice, not yet a Chromium WebUI registration. It must not be shipped as a standalone Electron application.

## Native integration target

Integrate the page as a Chromium WebUI, using the current branch's supported WebUI controller, data source, resource bundle and build target conventions. The exact C++ APIs and GN target must be selected only after the Chromium revision is pinned; Chromium WebUI interfaces evolve.

Required native bridge:
- Register an Orion new-tab WebUI URL and route the browser's new-tab navigation to it.
- Persist settings in the active Chromium profile (PrefService), not localStorage as the final storage of record.
- Expose wallpaper selection through a browser-owned file picker; copy approved images into profile-managed storage and validate image type/size.
- Keep navigation and search opening inside Chromium's tab model. Parallel search must create two foreground/background tabs through browser APIs, not depend on popup permissions.
- Use Chromium's extension service and existing extension management surfaces; do not implement a parallel extension runtime.

## Search behaviour

- Google: `https://www.google.com/search?q=`
- Yandex: `https://yandex.com/search/?text=`
- Both: create two tabs for the same encoded query.
- Address-bar navigation remains Chromium omnibox responsibility. The new-tab search field is a separate UI entry point and should call the browser navigation bridge.

## Security and persistence

- Do not inject arbitrary HTML into WebUI.
- Validate and constrain all messages from the page.
- Store user preferences per profile.
- Do not silently install CRX files or bypass extension policy.
- Keep the browser's normal permission, download, certificate and safe-browsing flows intact.

## Completion criteria

This slice is complete only when registered in a Windows Chromium build and verified for:
1. New-tab navigation and search.
2. Google, Yandex and two-tab search.
3. Theme preference persistence across restart.
4. Wallpaper selection and persistence through the profile.
5. Keyboard navigation, accessibility labels and responsive layout.
