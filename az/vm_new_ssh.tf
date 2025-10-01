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
variable "auto_assign_public_ip" {
   
}
variable "disable_password_authentication" {
}
variable "new_ssh_key_name" {
}

variable "bash" {
}
variable "approve_connection" {
}
variable "os_disk_name" {
}
variable "os_disk_size" {
}


# Create SSH key
resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Make it local for download
resource "local_file" "private_key" {
  content  = tls_private_key.ssh.private_key_pem
  filename = "${var.new_ssh_key_name}.pem"
}



resource "random_pet" "prefix" {
  length    = 2
  separator = "-"
}

resource "random_id" "random_id" {
  byte_length = 8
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
resource "azurerm_network_interface" "matious_nic" {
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
  network_interface_id      = azurerm_network_interface.matious_nic.id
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
  network_interface_ids           = [azurerm_network_interface.matious_nic.id]
  size                            = var.vm_size

  os_disk {
    name                 = var.os_disk_name
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = var.os_disk_size
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }
  admin_ssh_key {
    username   = var.admin_username
    public_key = tls_private_key.ssh.public_key_openssh
  }


  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.my_storage_account.primary_blob_endpoint
  }
}
# Conditional blocks for connection, file, and remote-exec
resource "null_resource" "execute" {
  count = var.approve_connection ? 1 : 0

  connection {
    host        = azurerm_linux_virtual_machine.main.public_ip_address
    user        = var.admin_username
    type        = "ssh"
    private_key = tls_private_key.ssh.private_key_pem
    timeout     = "1m"
    agent       = false
  }


  provisioner "remote-exec" {
    inline = [
      var.bash
    ]
  }
}
