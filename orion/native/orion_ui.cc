// Copyright 2026 Orion Browser contributors.
#include "chrome/browser/ui/webui/orion/orion_ui.h"
#include "chrome/browser/ui/webui/orion/grit/orion_resources.h"
#include "content/public/browser/web_contents.h"
#include "content/public/browser/web_ui.h"
#include "content/public/browser/web_ui_data_source.h"
namespace orion {
OrionUI::OrionUI(content::WebUI* web_ui)
    : content::WebUIController(web_ui) {
  content::WebUIDataSource* source = content::WebUIDataSource::CreateAndAdd(
      web_ui->GetWebContents()->GetBrowserContext(), "orion");
  source->AddResourcePath("orion.css", IDR_ORION_CSS);
  source->AddResourcePath("orion.js", IDR_ORION_JS);
  source->SetDefaultResource(IDR_ORION_INDEX_HTML);
}
}  // namespace orion
