# Define variables

variable "subnet" {

  type = object({
    name = string
    resource_group       = string
    vnet   = string
    address_prefix       = string
  })
  
   
}

# Subnet
resource "azurerm_subnet" "matious" {
  name                 = var.subnet.name
  resource_group_name  = var.subnet.resource_group
  virtual_network_name = var.subnet.vnet
  address_prefixes     = [var.subnet.address_prefix]

  delegation {
    name = "delegation"

    service_delegation {
      name    = "Microsoft.ContainerInstance/containerGroups"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action", "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action"]
    }
  }
}

