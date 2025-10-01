variable "location" {
}
variable "resource_group" {
}

variable "server_name" {
}
variable "security_group_id" {
}
variable "subnet_id" {
}
variable "vm_size" {
}

variable "admin_username" {
}
variable "admin_password" {
}
variable "disable_password_authentication" {
}

variable "auto_assign_public_ip" {
}


variable "existent_ssh_key_name" {
}


resource "random_pet" "prefix" {
  length    = 2
  separator = "-"
}

resource "random_id" "random_id" {
  byte_length = 8
}

data "azurerm_ssh_public_key" "SshPublicKey" {
  name                = var.existent_ssh_key_name
  resource_group_name = var.resource_group
}

# Create public IP optionaly
resource "azurerm_public_ip" "my_terraform_public_ip" {
  count               = var.auto_assign_public_ip ? 1 : 0
  name                = "${random_pet.prefix.id}-matious-public-ip"
  location            = var.location
  resource_group_name = var.resource_group
  allocation_method   = "Dynamic"
}



# Create network interface
resource "azurerm_network_interface" "my_terraform_nic" {
  name                = "${random_pet.prefix.id}-nic"
  location            = var.location
  resource_group_name = var.resource_group

  ip_configuration {
    name                          = "${random_pet.prefix.id}-matious"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.auto_assign_public_ip ? azurerm_public_ip.my_terraform_public_ip[0].id : null
  }
}

# Connect the security group to the network interface
resource "azurerm_network_interface_security_group_association" "example" {
  network_interface_id      = azurerm_network_interface.my_terraform_nic.id
  network_security_group_id = var.security_group_id

}

# Create storage account for boot diagnostics
resource "azurerm_storage_account" "my_storage_account" {
  name                     = "mat${random_id.random_id.hex}"
  location                 = var.location
  resource_group_name      = var.resource_group
  account_tier             = "Standard"
  account_replication_type = "LRS"
}


resource "azurerm_linux_virtual_machine" "main" {
  name                            = var.server_name
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = var.disable_password_authentication
  location                        = var.location
  resource_group_name             = var.resource_group
  network_interface_ids           = [azurerm_network_interface.my_terraform_nic.id]
  size                            = var.vm_size

  os_disk {
    name                 = "myOsDisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }
  admin_ssh_key {
    username   = var.admin_username
    public_key = data.azurerm_ssh_public_key.SshPublicKey.public_key
  }


  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.my_storage_account.primary_blob_endpoint
  }
}
