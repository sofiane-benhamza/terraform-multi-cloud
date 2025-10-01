variable "rg_name" {
    type = string
    description = "resource group name"
}
variable "rg_location" {
  type = string
  description = "resource group location"
}

resource "azurerm_resource_group" "example" {
  name     = var.rg_name
  location = var.rg_location
}