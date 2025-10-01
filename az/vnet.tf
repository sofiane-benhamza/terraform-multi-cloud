variable "network_address" {
  type        = string
  description = "network addr of the vnet,  example: 10.0.0.0/24"
}
variable "dns_servers" {
  type        = list(string)
  description = "list of dns servers"
}
variable "vnet_name" {
  type        = string
  description = "vnet name in azure"
}
variable "location" {
  type        = string
  description = "where to install the vnet"
}
variable "resource_group" {
  type        = string
  description = "resource group to create the vnet within"
}

resource "azurerm_virtual_network" "example" {
  name                = var.vnet_name
  location            = var.location
  resource_group_name = var.resource_group
  address_space       = [var.network_address]
  dns_servers         = var.dns_servers

  tags = {
    environment = "matious-core"
  }
}
