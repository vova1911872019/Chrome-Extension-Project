// Copyright 2026 Orion Browser contributors.
#ifndef CHROME_BROWSER_UI_WEBUI_ORION_ORION_UI_H_
#define CHROME_BROWSER_UI_WEBUI_ORION_ORION_UI_H_
#include "content/public/browser/webui_config.h"
#include "content/public/browser/web_ui_controller.h"
#include "content/public/common/url_constants.h"
namespace orion {
class OrionUI : public content::WebUIController {
 public:
  explicit OrionUI(content::WebUI* web_ui);
};
class OrionUIConfig : public content::DefaultWebUIConfig<OrionUI> {
 public:
  OrionUIConfig()
      : DefaultWebUIConfig(content::kChromeUIScheme, "orion") {}
};
}  // namespace orion
#endif  // CHROME_BROWSER_UI_WEBUI_ORION_ORION_UI_H_
