variable "azure_web_app" {
  type = object({
    location            = string
    resource_group = string
    web_app_name        = string
    sku_size            = string
    sku_tier            = string
  })
}


resource "azurerm_static_web_app" "matious" {
  location            = var.azure_web_app.location
  resource_group_name = var.azure_web_app.resource_group
  name                = var.azure_web_app.web_app_name
  sku_size            = var.azure_web_app.sku_size
  sku_tier            = var.azure_web_app.sku_tier
}