[CmdletBinding()]
param(
    [string]$SourceDir = (Join-Path $env:USERPROFILE "OrionChromium\chromium\src"),
    [string]$OrionRepo = (Split-Path $PSScriptRoot -Parent),
    [string]$ExpectedRevision = "f26d35916422bec2c3e3f8447eb6ecd068c43095"
)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$SourceDir = [IO.Path]::GetFullPath($SourceDir)
$OrionRepo = [IO.Path]::GetFullPath($OrionRepo)
$actual = (git -C $SourceDir rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0 -or $actual -ne $ExpectedRevision) { throw "Refusing to patch an unpinned Chromium tree. Expected $ExpectedRevision; found $actual." }
$nativeSource = Join-Path $OrionRepo "orion\native"
$uiSource = Join-Path $OrionRepo "orion\ui\newtab"
$target = Join-Path $SourceDir "chrome\browser\ui\webui\orion"
$resources = Join-Path $target "resources"
New-Item -ItemType Directory -Force -Path $resources | Out-Null
Copy-Item (Join-Path $nativeSource "orion_ui.h") $target -Force
Copy-Item (Join-Path $nativeSource "orion_ui.cc") $target -Force
Copy-Item (Join-Path $nativeSource "BUILD.gn") $target -Force
Copy-Item (Join-Path $nativeSource "resources.grd") $target -Force
Copy-Item (Join-Path $uiSource "index.html") (Join-Path $resources "index.html") -Force
Copy-Item (Join-Path $uiSource "orion.css") (Join-Path $resources "orion.css") -Force
Copy-Item (Join-Path $uiSource "orion.js") (Join-Path $resources "orion.js") -Force
function Write-Utf8NoBom([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, [Text.UTF8Encoding]::new($false)) }
function Add-AfterOnce([string]$Path, [string]$Marker, [string]$Addition, [string]$Label) {
  $text = (Get-Content -LiteralPath $Path -Raw).Replace("`r`n", "`n")
  $Marker = $Marker.Replace("`r`n", "`n")
  $Addition = $Addition.Replace("`r`n", "`n")
  if ($text.Contains($Addition.Trim())) { return }
  if (-not $text.Contains($Marker)) { throw "Could not find integration marker $Label in $Path. No fuzzy edit attempted." }
  $count = [regex]::Matches($text, [regex]::Escape($Marker)).Count
  if ($count -ne 1) { throw "Expected one marker for $Label in $Path; found $count. No edit applied." }
  Write-Utf8NoBom $Path ($text.Replace($Marker, $Marker + $Addition))
}
function Replace-Once([string]$Path, [string]$Marker, [string]$Replacement, [string]$Label) {
  $text = (Get-Content -LiteralPath $Path -Raw).Replace("`r`n", "`n")
  $Marker = $Marker.Replace("`r`n", "`n")
  $Replacement = $Replacement.Replace("`r`n", "`n")
  if ($text.Contains($Replacement)) { return }
  if (-not $text.Contains($Marker)) { throw "Could not find integration marker $Label in $Path. No fuzzy edit attempted." }
  $count = [regex]::Matches($text, [regex]::Escape($Marker)).Count
  if ($count -ne 1) { throw "Expected one marker for $Label in $Path; found $count. No edit applied." }
  Write-Utf8NoBom $Path ($text.Replace($Marker, $Replacement))
}
$configFile = Join-Path $SourceDir "chrome\browser\ui\webui\chrome_web_ui_configs.cc"
$include = "`n#include `"chrome/browser/ui/webui/orion/orion_ui.h`""
Add-AfterOnce $configFile '#include "chrome/browser/ui/webui/about/about_ui.h"' $include "Orion include"
$registration = "`n  map.AddWebUIConfig(std::make_unique<orion::OrionUIConfig>());"
Add-AfterOnce $configFile "  auto& map = content::WebUIConfigMap::GetInstance();" $registration "Orion WebUI registration"
$webuiGn = Join-Path $SourceDir "chrome\browser\ui\webui\BUILD.gn"
Add-AfterOnce $webuiGn '    "//chrome/browser/ui/webui/version",' "`n    `"//chrome/browser/ui/webui/orion:orion`"," "Orion GN dependency"
$resourcesGn = Join-Path $SourceDir "chrome\browser\resources\BUILD.gn"
Add-AfterOnce $resourcesGn '    "$root_gen_dir/chrome/omnibox_internals_resources.pak",' "`n    `"`$root_gen_dir/chrome/orion_resources.pak`"," "Orion resource pack"
Replace-Once $resourcesGn '  deps = [ ":dev_ui_resources" ]' '  deps = [ ":dev_ui_resources", "//chrome/browser/ui/webui/orion:resources" ]' "Orion resource generation dependency"
Write-Host "Orion WebUI sources copied and registered with Chromium."
Write-Host "The Orion resource pack is included in dev_ui_resources.pak."
Write-Host "After a successful build, open chrome://orion/."
$ntpSource = Join-Path $SourceDir "chrome\browser\ui\webui\new_tab_page\new_tab_page_ui.cc"
Add-AfterOnce $ntpSource '#include "chrome/grit/new_tab_page_resources.h"' "`n#include `"chrome/grit/orion_resources.h`"" "Orion NTP resource include"
$ntpSetup = "  webui::SetupWebUIDataSource(source, kNewTabPageResources,`n                              IDR_NEW_TAB_PAGE_NEW_TAB_PAGE_HTML);"
$ntpOverride = "`n  source->AddResourcePath(`"orion.css`", IDR_ORION_CSS);`n  source->AddResourcePath(`"orion.js`", IDR_ORION_JS);`n  source->SetDefaultResource(IDR_ORION_INDEX_HTML);"
Add-AfterOnce $ntpSource $ntpSetup $ntpOverride "Orion new-tab resource override"
$ntpGn = Join-Path $SourceDir "chrome\browser\ui\webui\new_tab_page\BUILD.gn"
Add-AfterOnce $ntpGn '    "//chrome/browser/resources/new_tab_shared:resources",' "`n    `"//chrome/browser/ui/webui/orion:resources`"," "Orion NTP resource dependency"

Write-Host "The browser new-tab page now points to Orion resources (chrome://newtab/)."

